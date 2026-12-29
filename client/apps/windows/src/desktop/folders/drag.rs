//! Rune payload drags provide threshold, click suppression, Escape cancellation,
//! edge scrolling and local coordinates, also at fractional display scales.
use super::*;
use rune::{DragPayload, Key, Mods, PointerEvent};

fn step(s: &mut Desktop, source: &Target, up: bool) {
    if s.working {
        return;
    }
    let Some((g, tree)) = source.find(&s.groups) else {
        return;
    };
    let parent = tree.parent(&source.id);
    let siblings: Vec<_> = rows(g, false, &s.folders.folded, None)
        .into_iter()
        .filter(|e| {
            !matches!(e.kind, Row::Files(_)) && !matches!(e.kind,Row::Folder(f) if f.project)
        })
        .map(|e| e.kind.id())
        .filter(|id| tree.parent(id) == parent)
        .collect();
    let Some(index) = siblings.iter().position(|&id| id == source.id) else {
        return;
    };
    let next = if up {
        index.checked_sub(1)
    } else {
        Some(index + 1)
    };
    if let Some(anchor) = next.and_then(|i| siblings.get(i)) {
        source.submit(
            s,
            Change::OrderRow {
                item: source.id.clone(),
                parent: parent.into(),
                anchor: (*anchor).into(),
                edge: if up { Edge::Before } else { Edge::After },
            },
        );
    }
}

pub(in crate::desktop) fn draggable(g: &Group, id: &str, name: &str, item: El) -> El {
    let source = Target::new(g, id);
    let key = source.clone();
    item.on_drag_payload(move |s: &Desktop| {
        (!s.working && !s.archive.showing && source.find(&s.groups).is_some())
            .then(|| DragPayload::new(source.clone()))
    })
    .drag_preview_label(name.chars().take(25).collect::<String>())
    .on_payload_drag_end(|s: &mut Desktop, _, _| s.folders.over = None)
    .on_key(move |s: &mut Desktop, e: &rune::KeyEvent, _| {
        if e.mods == Mods::ALT && matches!(e.key, Key::Up | Key::Down) {
            step(s, &key, e.key == Key::Up);
            return true;
        }
        false
    })
}

#[derive(Clone)]
struct Destination {
    row: Target,
    folder: bool,
}

impl Destination {
    fn change(&self, s: &Desktop, from: &Target, point: PointerEvent) -> Option<(Edge, Change)> {
        if s.working
            || s.archive.showing
            || from.owner != self.row.owner
            || from.id == self.row.id
            || from.binding != self.row.binding
        {
            return None;
        }
        let (_, tree) = from.find(&s.groups)?;
        let id = &self.row.id;
        let fraction = point.y / point.h.max(1.);
        let edge = if id.is_empty()
            || (self.folder
                && (tree.folder(id).is_some_and(|f| f.project)
                    || (0.25..=0.75).contains(&fraction)))
        {
            Edge::Inside
        } else if fraction < 0.5 {
            Edge::Before
        } else {
            Edge::After
        };
        let (parent, anchor) = if edge == Edge::Inside {
            (id.as_str(), "")
        } else {
            (tree.parent(id), id.as_str())
        };
        if !tree.allows(&from.id, parent) {
            return None;
        }
        Some((
            edge,
            Change::OrderRow {
                item: from.id.clone(),
                parent: parent.into(),
                anchor: anchor.into(),
                edge,
            },
        ))
    }
}

pub(in crate::desktop) fn drop_host(s: &Desktop, g: &Group, header: El) -> El {
    drop_row(s, g, "", true, 0., header)
}
pub(in crate::desktop) fn drop_row(
    s: &Desktop,
    g: &Group,
    id: &str,
    folder: bool,
    indent: f32,
    mut row: El,
) -> El {
    let dest = Destination {
        row: Target::new(g, id),
        folder,
    };
    let marker = if id.is_empty() {
        format!("host-{}", dest.row.owner)
    } else {
        id.into()
    };
    if let Some((_, edge)) = s.folders.over.as_ref().filter(|(key, _)| *key == marker) {
        let indicator = el().key(format!("insert-{marker}"));
        row = row.child(match edge {
            Edge::Inside => indicator
                .pin(Some(0.), Some(0.), Some(0.), Some(0.))
                .radius(RADIUS_ROW)
                .fill(c(INK).alpha(0.07))
                .border(CONTROL_STROKE, c(SUB)),
            Edge::Before | Edge::After => indicator
                .pin(
                    Some(indent + SPACE_SM),
                    (*edge == Edge::Before).then_some(0.),
                    Some(SPACE_XS),
                    (*edge == Edge::After).then_some(0.),
                )
                .h(2.)
                .radius(1.)
                .fill(c(ACTION)),
        });
    }
    let hover = dest.clone();
    let owner = dest.row.owner.clone();
    row.accepts_payload(move |s: &Desktop, p| {
        !s.working && p.downcast_ref::<Target>().is_some_and(|f| f.owner == owner)
    })
    .on_payload_hover(move |s: &mut Desktop, h, _| {
        if h.left() {
            if s.folders.over.as_ref().is_some_and(|(k, _)| k == &marker) {
                s.folders.over = None
            }
        } else if let (Some(source), Some(p)) = (h.downcast_ref::<Target>(), h.point()) {
            s.folders.over = hover
                .change(s, source, p)
                .map(|(edge, _)| (marker.clone(), edge));
        }
    })
    .on_payload_drop_as(move |s: &mut Desktop, source: &Target, point, _| {
        s.folders.over = None;
        if let Some((_, change)) = dest.change(s, source, point) {
            source.submit(s, change)
        }
    })
}
