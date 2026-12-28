fn main() {
    println!("cargo:rerun-if-changed=../../assets/rewire.ico");
    println!("cargo:rerun-if-changed=../../assets/rewire-dark.ico");
    println!("cargo:rerun-if-changed=build.rs");
    println!("cargo:rerun-if-changed=../../../design/file-icons/LICENSE");
    let mut res = winresource::WindowsResource::new();
    res.append_rc_content(r#"FILE_ICON_LICENSE RCDATA "../../../design/file-icons/LICENSE""#);
    res.set_icon("../../assets/rewire.ico")
        .set_icon_with_id("../../assets/rewire-dark.ico", "2")
        .set("FileDescription","Rewire Agent")
        .set("ProductName","Rewire Agent")
        .set("OriginalFilename","Rewire-Agent.exe")
        .set("FileVersion",env!("CARGO_PKG_VERSION"))
        .set("ProductVersion",env!("CARGO_PKG_VERSION"))
        .set_manifest(r#"<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<assembly xmlns="urn:schemas-microsoft-com:asm.v1" manifestVersion="1.0">
  <trustInfo xmlns="urn:schemas-microsoft-com:asm.v3"><security><requestedPrivileges>
    <requestedExecutionLevel level="asInvoker" uiAccess="false"/>
  </requestedPrivileges></security></trustInfo>
  <application xmlns="urn:schemas-microsoft-com:asm.v3"><windowsSettings>
    <dpiAwareness xmlns="http://schemas.microsoft.com/SMI/2016/WindowsSettings">PerMonitorV2,PerMonitor</dpiAwareness>
    <longPathAware xmlns="http://schemas.microsoft.com/SMI/2016/WindowsSettings">true</longPathAware>
  </windowsSettings></application>
</assembly>"#);
    res.compile().expect("Windows SDK resource compiler");
}
