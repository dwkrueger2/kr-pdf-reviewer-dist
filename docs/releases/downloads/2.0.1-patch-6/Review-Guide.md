# 17 — Review Editing and Page Assembly

<small>Version 1.2</small><br>
<small>Updated Dec 15, 2026 12:48pm</small>

## View and Edit states

Documents open in **View** state. The controls icon beside the filename, Ctrl+E or **Edit → Edit PDF** enters **Edit** state. The editing palette, page checkboxes, page operations and PDF editing menu commands are only active in Edit state; leaving it returns the reader to a quiet viewing surface. The version marker beneath the application icon uses the current `v1.1.0p18` patch form and its tooltip also identifies the current state.

Digitally signed and encrypted documents show a lock status beside the filename. A signed document says **Locked - Digitally signed** and remains readable, but Edit is unavailable because changing bytes would invalidate the signed original. The encrypted state has the same protection for authoring. The explanation is available from the lock tooltip and the status message; use an authorized unencrypted working copy when editing is required.

## Review annotations

Choose a **Review tool** above the document. Highlight, Underline and Strike-through use real selected PDF text; drag across text and release. Scanned pages without embedded text require OCR, which remains pending. Lines, arrows, rectangles, ellipses and ink use a drag gesture. Text, callouts and sticky notes open a dialog at the clicked location. Color and width controls affect the selected tool. The document's existing text, fonts and scan pixels remain separate from these overlays.

For keyboard placement, choose a tool and use **Add Comment** or Ctrl+Alt+M; set its page-coordinate bounds in the dialog. For text markup, select text first. **Select text** leaves the native PDF text selection active; **Select object** targets only objects created by KR PDF Reviewer. Click-dragging an object moves it inside its dashed hit box; arrow keys move it, Shift increases the step, Enter edits and Delete removes it. Keyboard tool shortcuts are V (text), O (object), H (highlight), U (underline), K (strike-through), L (line), A (arrow), R (rectangle), E (ellipse), I (ink), T (overlay text), C (callout), and N (sticky note). Undo/redo use the toolbar or Ctrl+Z/Ctrl+Y when focus is outside a text field. Text fields retain normal text undo. History holds up to 100 operations for the current session; it is not embedded in the saved PDF.

The right **Objects** tab lists KR review objects. Filter them, jump to their pages, select them for a dashed on-page hit box, edit their properties, and bring them to the front or send them to the back. Drawings are named `Arrow_1`, `Rectangle_1`, `DrawnLine_1`, and so on; text and callout objects expose compact inline text fields. Sticky notes retain resolve/reopen actions. Saved files retain annotation coordinates, author/time and resolution state. This is a local review workflow, without threaded replies, accounts or online review. Existing third-party page annotations are preserved and displayed where PDF.js supports them, but are not exposed as editable KR objects.

The **Tools** button opens a compact native floating palette that can be moved outside the main PDF window. Select one tool in that palette to make it active; the active item is highlighted. **Add Comment** creates a note at the current page. The palette replaces the always-visible tool selector, keeping View state focused on reading.

Overlay text uses standard PDF Helvetica and supported Western European characters. Unsupported glyphs or text that does not fit produce an error before saving; enlarge the bounds or shorten/change the text. Comment bodies support Unicode. Existing source fonts are not substituted.

## Image-only PDFs and scanned pages

The renderer ships PDF.js decoder assets, including the JBIG2 WASM decoder used by many scanned certificates. A PDF.js warning such as `Jbig2Error: JBig2 failed to initialize` means the decoder asset was missing or could not initialize; it is a renderer/deployment problem, not evidence that the PDF has zero pages. The application build now copies these assets into `dist/renderer/wasm` and the packaged ASAR. Image-only pages remain non-selectable until OCR is implemented, but their visible image should render.

## Organize and assemble pages

Use the right **Pages** tab and its checkboxes to select pages. Move selected pages up/down or drag thumbnails into a new order. Delete removes the selected pages from the working copy, with undo; the last page cannot be deleted. Extraction saves the selected pages in their current order to a new PDF and leaves the open review unchanged. Deletion and drawing opaque shapes are **not secure redaction**.

**Insert pages** opens a native multi-file PDF picker. Review each source's page range/order, reorder the sources, and choose the insertion position (0 means before the first page). **Combine PDFs** appends the selected source pages to the currently open document in the reviewed order; first open the PDF that should begin the combined document. Blank-page creation and deliberate saved-page rotation remain pending. Existing page sizes and source rotations are preserved.

While in Edit state, drag one or more PDF files from Explorer over the right page pane. A thick teal insertion line expands to **Insert Pages Here** at the pointer's position. Drop on that line to open the range/order dialog with that insertion position preselected. Dropping one or more PDFs onto the main document surface opens them as separate tabs in Explorer order; if the current review has unsaved edits, one succinct multi-file confirmation asks you to continue editing or discard the edits before the batch opens. Dragging an existing thumbnail shows **Move Pages Here** and auto-scrolls the pane when the pointer enters its upper or lower edge zone. The scroll speed increases with edge distance, and the insertion marker remains visible while the list moves.

File → Open PDF accepts multiple selections. Explorer open commands and repeated warm launches are coalesced into the same ordered tab batch, and each tab remembers its last page when you switch away and return. A failed file is reported without preventing valid files in the batch from opening.

Imports are limited to 20 PDFs per selection, 30 source snapshots in the review and 512 MiB combined source bytes. A review allows up to 2,000 pages and 5,000 annotations. These are bounded local workflows, not unbounded archival batch processing.

## Save edited copies safely

**Save edits** (Ctrl+S) first asks for a new edited-copy filename. It never replaces any opened/imported source PDF, including another path to the same file. Later Save edits updates only the unchanged output owned by that review session. **Save As…** (Ctrl+Shift+S) asks for a new destination. Existing unrelated destinations require deliberate native replacement approval. The toolbar's **Save original copy** command remains a byte-identical source-copy operation; it does not include unsaved annotations or page operations.

The writer runs away from the main application thread. Before writing, the application validates source capabilities and hashes, produces bytes in memory and independently reparses the output with PDF.js. Assembly warnings require confirmation. Commit rechecks sources/destination, writes and flushes a temporary sibling, verifies its hash and completes the file operation. Cancellation, permission failures, changed sources and destination races leave edits available and originals intact. Source changes require reopening/reconciling the source; the application does not silently merge another program's modifications.

An unsaved-state marker and native close/open confirmation protect work. A small private recovery draft is saved under Electron's per-user application-data directory as **ReviewDraft.json**. It contains source paths/hashes, annotation text and page-operation state, so it can contain sensitive review content. It contains no PDF bytes or opening passwords and is not a general diagnostic log. After an abnormal exit, choose Restore review or Discard; restore requires unchanged sources. Deliberately discarded work removes the draft. Recovery restores current edits, not historical undo steps. Uninstall may leave user application data.

## Preservation and unsupported cases

Annotation-only saves preserve original page content/resources and document structures. A complete reorder of the original document reuses the original page objects and preserves tested direct bookmark/form targets. Page labels and tagged reading order are not recalculated; inspect them after reordering. These workflows add standard PDF annotation dictionaries with vector appearance streams, rather than flattening or rasterizing the original pages. Independently reopening the edited copy displays the saved annotations without KR's overlay painter.

Insert/delete/extract/combine creates a derived page assembly. Before saving, the application warns that document-level outlines/bookmarks, attachments, page labels, named destinations and accessibility tags are not carried across. Internal GoTo links are disabled in assembly copies rather than retained with incorrect targets. External links and supported page annotations remain page content, but no claim of universal feature preservation is made. Original source files remain unchanged.

Forms, XFA and portfolio documents can receive annotations and a full original-page reorder, but partial extraction/deletion and multi-document assembly are blocked. Signed PDFs and password-encrypted PDFs remain readable but authoring/import is blocked; no signature or security is silently stripped. Certificate validation, encrypted/protected output, flattening, bookmark authoring, arbitrary third-party annotation editing and source-text/scan editing are outside this milestone.

See [feature catalog](10_Competitor_Product_Features.md), [implementation boundaries](06_Page_Editing_And_Save_Plan.md), [verification](distribution-verification.json) and [batch 16 report](patch-notes/Patch016_12_14.md).
