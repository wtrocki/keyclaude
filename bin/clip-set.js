// Usage: OUTCOME_TEXT=... OUTCOME_HTML=... osascript -l JavaScript bin/clip-set.js
// Writes plain text + HTML flavors to the macOS clipboard so rich-text apps (Slack) keep links.
ObjC.import('AppKit');
ObjC.import('Foundation');
const env = $.NSProcessInfo.processInfo.environment;
const text = ObjC.unwrap(env.objectForKey('OUTCOME_TEXT')) || '';
const html = ObjC.unwrap(env.objectForKey('OUTCOME_HTML')) || '';
const pb = $.NSPasteboard.generalPasteboard;
pb.clearContents;
pb.setStringForType($(text), $.NSPasteboardTypeString);
if (html) pb.setStringForType($(html), $.NSPasteboardTypeHTML);
