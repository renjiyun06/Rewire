use super::*;

#[test]
fn drive_mask_emits_absolute_paths_in_letter_order_without_probing_disks() {
    assert!(drive_roots(0).is_empty());
    let mask = (1 << 2) | (1 << 3) | (1 << 5) | (1 << 25) | (1 << 31);
    assert_eq!(
        drive_roots(mask),
        [r"C:\", r"D:\", r"F:\", r"Z:\"].map(PathBuf::from)
    );
}

#[test]
fn explicit_project_roots_never_expand_to_defaults() {
    use std::ffi::OsStr;
    assert!(roots(Some(OsStr::new(""))).is_empty());
    assert!(roots(Some(OsStr::new("relative"))).is_empty());
    let tmp = env::temp_dir().join("项目");
    let values = env::join_paths([tmp.as_path(), tmp.as_path()]).unwrap();
    assert_eq!(roots(Some(&values)), [tmp]);
}

#[cfg(windows)]
#[test]
fn windows_picker_lists_the_system_drive_and_returns_to_the_drive_list() {
    let allowed = roots(None);
    let windows = PathBuf::from(env::var_os("SystemRoot").unwrap());
    let drive: PathBuf = windows.components().take(2).collect();
    assert!(allowed.contains(&drive));
    let mut q = Request {
        key: "drives".into(),
        action: "pick".into(),
        path: String::new(),
        parts: vec![],
        offset: 0,
    };
    let page = browse(&q, &allowed).unwrap();
    assert_eq!(page["separator"], "\\");
    assert!(
        page["items"]
            .as_array()
            .unwrap()
            .contains(&json!([drive, "dir"]))
    );
    q.path = drive.to_str().unwrap().into();
    let page = browse(&q, &allowed).unwrap();
    assert_eq!(page["path"], json!(drive));
    assert_eq!(page["parent"], "");
    assert_eq!(browse(&q, &[]), Err(DENIED));
    for path in [
        r"C:relative",
        r"\\host\share",
        r"\\?\C:\",
        r"\\.\PhysicalDrive0",
    ] {
        q.path = path.into();
        assert_eq!(browse(&q, &allowed), Err(DENIED));
    }
}

#[cfg(target_os = "linux")]
#[test]
fn linux_defaults_to_the_agent_home_directory() {
    assert_eq!(roots(None), [PathBuf::from(env::var_os("HOME").unwrap())]);
}

fn fixture(test: impl FnOnce(Request, PathBuf, PathBuf)) {
    let tmp = env::temp_dir().join(uuid::Uuid::new_v4().to_string());
    let root = tmp.join("工作");
    fs::create_dir_all(root.join("子目录")).unwrap();
    fs::write(root.join("file.txt"), "never send file contents").unwrap();
    fs::write(root.join("子目录").join("deep.txt"), "private").unwrap();
    test(
        Request {
            key: "k".into(),
            action: "list".into(),
            path: root.to_str().unwrap().into(),
            parts: vec![],
            offset: 0,
        },
        root,
        tmp.clone(),
    );
    fs::remove_dir_all(tmp).unwrap();
}

#[test]
fn picker_and_expansion_only_return_immediate_names() {
    fixture(|mut q, root, _| {
        let allowed = &[root];
        let first = browse(&q, allowed).unwrap();
        assert_eq!(
            first["items"],
            json!([["子目录", "dir"], ["file.txt", "file"]])
        );
        assert!(!first.to_string().contains("contents"));
        q.parts.push("子目录".into());
        assert_eq!(
            browse(&q, allowed).unwrap()["items"],
            json!([["deep.txt", "file"]])
        );
        q.parts.clear();
        q.action = "pick".into();
        assert_eq!(
            browse(&q, allowed).unwrap()["items"],
            json!([["子目录", "dir"]])
        );
        q.action = "check".into();
        assert_eq!(browse(&q, allowed).unwrap()["items"], json!([]));
        q.action = "pick".into();
        q.path.clear();
        assert_eq!(
            browse(&q, allowed).unwrap()["items"],
            json!([[allowed[0], "dir"]])
        );
    })
}

#[test]
fn paths_must_stay_under_an_approved_root() {
    fixture(|mut q, root, tmp| {
        let allowed = &[root.clone()];
        for value in [".", "..", "/", "../工作", "x/y", "x\0"] {
            q.parts = vec![value.into()];
            assert!(browse(&q, allowed).is_err());
        }
        #[cfg(windows)]
        for value in [
            "D:",
            "C:\\",
            "..\\outside",
            "\\\\host\\dir",
            "NUL",
            "a:b",
            ".. ",
        ] {
            q.parts = vec![value.into()];
            assert!(browse(&q, allowed).is_err());
        }
        q.parts = vec!["file.txt".into()];
        assert!(browse(&q, allowed).is_err());
        q.parts.clear();
        for outside in [tmp.join("工作2"), tmp.clone(), root.join("..")] {
            q.path = outside.to_string_lossy().into();
            assert_eq!(browse(&q, allowed), Err(DENIED));
        }
        #[cfg(unix)]
        {
            std::os::unix::fs::symlink(&tmp, root.join("alias")).unwrap();
            q.path = root.to_string_lossy().into();
            assert!(
                browse(&q, allowed).unwrap()["items"]
                    .as_array()
                    .unwrap()
                    .contains(&json!(["alias", "link"]))
            );
            q.parts = vec!["alias".into()];
            assert!(browse(&q, allowed).is_err());
            q.parts.clear();
            q.action = "check".into();
            q.path = root.join("alias").to_string_lossy().into();
            assert!(browse(&q, allowed).is_err());
        }
    })
}

#[test]
fn large_directories_are_sorted_and_paged() {
    fixture(|mut q, root, _| {
        for i in (0..PAGE).rev() {
            fs::write(root.join(format!("item-{i:03}")), []).unwrap()
        }
        let allowed = &[root];
        let first = browse(&q, allowed).unwrap();
        assert_eq!(first["items"].as_array().unwrap().len(), PAGE);
        assert_eq!(first["next"], PAGE);
        q.offset = PAGE;
        let last = browse(&q, allowed).unwrap();
        assert_eq!(
            last["items"],
            json!([["item-062", "file"], ["item-063", "file"]])
        );
        assert!(last["next"].is_null());
    })
}

// Launched only by server/test-projects.py on a disposable loopback image.
#[test]
fn download_returns_exact_blocks_and_detects_invalid_sources() {
    use crate::wire::projects::DOWNLOAD_BLOCK;
    use sha2::{Digest, Sha256};
    fixture(|mut q, root, tmp| {
        let allowed = std::slice::from_ref(&root);
        q.action = "download".into();
        assert_eq!(browse(&q, allowed), Err(DENIED));
        let src = root.join("子目录/合同.xlsx");
        q.parts = vec!["子目录".into(), "合同.xlsx".into()];
        let bytes = vec![0xaf; DOWNLOAD_BLOCK as usize + 7];
        fs::write(&src, &bytes).unwrap();
        let head = browse(&q, allowed).unwrap();
        assert_eq!(head["size"], bytes.len());
        assert_eq!(
            head["data"],
            rune_base64::STANDARD.encode(&bytes[..DOWNLOAD_BLOCK as usize])
        );
        q.offset = 1;
        let last = browse(&q, allowed).unwrap();
        assert_eq!(last["version"], head["version"]);
        assert_eq!(last["offset"], 1);
        assert_eq!(last["digest"], format!("{:x}", Sha256::digest([0xaf; 7])));
        assert_eq!(last["data"], rune_base64::STANDARD.encode(&[0xaf; 7]));
        q.offset = 2;
        assert_eq!(browse(&q, allowed), Err("file-changed"));
        q.offset = 0;
        fs::rename(&src, tmp.join("old")).unwrap();
        fs::write(&src, &bytes).unwrap();
        assert_ne!(browse(&q, allowed).unwrap()["version"], head["version"]);
        fs::write(&src, []).unwrap();
        assert_eq!(browse(&q, allowed).unwrap()["data"], "");
        assert_eq!(browse(&q, &[]), Err(DENIED));
        fs::hard_link(&src, tmp.join("other")).unwrap();
        assert_eq!(browse(&q, allowed), Err(DENIED));
        for name in ["..", "x/y", "子目录"] {
            q.parts = vec![name.into()];
            assert!(browse(&q, allowed).is_err());
        }
        #[cfg(unix)]
        {
            std::os::unix::fs::symlink(tmp.join("old"), root.join("link")).unwrap();
            q.parts = vec!["link".into()];
            assert!(browse(&q, allowed).is_err());
        }
    });
}

// Register without an executor, just like a machine awaiting initial login.
#[test]
#[ignore = "requires the isolated loopback relay"]
fn project_node() {
    let port: u16 = env::var("REWIRE_PROJECT_TEST_PORT")
        .unwrap()
        .parse()
        .unwrap();
    let wire = Wire::at("ProjectNode", &format!("127.0.0.1:{port}"));
    wire.register(&"f".repeat(64), None).unwrap();
    let tx = start(wire.clone());
    for _ in 0..160 {
        let result = wire
            .take_with_host(|| {}, |q| tx.try_send(q).unwrap())
            .unwrap();
        assert!(result.is_none());
    }
}

#[test]
fn preview_is_explicit_scoped_bounded_and_never_follows_a_link() {
    fixture(|mut q, root, tmp| {
        let allowed = std::slice::from_ref(&root);
        q.action = "read".into();
        assert_eq!(browse(&q, allowed), Err(DENIED));
        let f = root.join("子目录/文档.md");
        fs::write(&f, "\u{feff}# 预览\n").unwrap();
        q.parts = vec!["子目录".into(), "文档.md".into()];
        let text = browse(&q, allowed).unwrap();
        assert_eq!(
            text,
            json!({"kind":"text","data":rune_base64::STANDARD.encode("# 预览\n".as_bytes())})
        );
        assert_eq!(browse(&q, &[]), Err(DENIED));
        q.offset = 1;
        assert_eq!(browse(&q, allowed), Err(DENIED));
        q.offset = 0;
        fs::write(&f, [0, 1, 2]).unwrap();
        assert_eq!(browse(&q, allowed), Err("file-unsupported"));
        fs::write(&f, [0xff]).unwrap();
        assert_eq!(browse(&q, allowed), Err("file-unsupported"));
        fs::write(&f, vec![b'x'; preview::TEXT_LIMIT + 1]).unwrap();
        assert_eq!(browse(&q, allowed), Err("file-size"));
        fs::write(&f, []).unwrap();
        assert_eq!(browse(&q, allowed).unwrap()["data"], "");
        fs::hard_link(&f, tmp.join("other")).unwrap();
        assert_eq!(browse(&q, allowed), Err(DENIED));
        for parts in [vec!["..", "other"], vec!["子目录"], vec!["子目录/文档.md"]] {
            q.parts = parts.into_iter().map(String::from).collect();
            assert!(browse(&q, allowed).is_err());
        }
        #[cfg(unix)]
        {
            use std::os::unix::fs::symlink;
            symlink(tmp.join("other"), root.join("link")).unwrap();
            symlink(&tmp, root.join("outside")).unwrap();
            for parts in [vec!["link"], vec!["outside", "other"]] {
                q.parts = parts.into_iter().map(String::from).collect();
                assert!(browse(&q, allowed).is_err());
            }
        }
        fs::write(
            root.join("icon.PNG"),
            include_bytes!("../../../../assets/tray-dark-32.png"),
        )
        .unwrap();
        q.parts = vec!["icon.PNG".into()];
        let png = browse(&q, allowed).unwrap();
        assert_eq!(png["kind"], "png");
        assert!(png["data"].as_str().unwrap().starts_with("iVBOR"));
    });
}
