# Task: check where root-verse passages are placed in the Tarkajvala (autocommentary on Madhyamakahridaya)

Folder: C:/Users/LENOVO/Obside/Blaze-of-Reasoning-rails/0-INBOX/temp/TX-rtog/  (no python; use Read, perl, grep). Never edit anything under 1-SOURCES. Do not open other vaults. Edit nothing except your own output file.

The root verses will be inserted into the commentary as Obsidian transclusions, each directly ABOVE the place where the commentary takes up those words. The commentary usually quotes the root verses itself (as verse lines or inside prose, often with variant wording) and explains them. A program proposed places by matching words; most are exact and are not sent to you. Your K file (review-K.txt, K is in your prompt) holds only the doubtful verses: matched inside a prose line, weak word match, or not found. The user asked for this to be done very carefully: judge by the meaning of the commentary's words, not only by word overlap.

Each block gives: the root lines (id:line-number), the proposal (which root lines go at which commentary line and character offset), and a commentary excerpt "L<source line>\t<text>" in which ⟦id:first-last⟧ marks exactly where those root lines are proposed to be inserted (the marker is not part of the text; long lines are shortened with ……). The full commentary is source-snapshot.md (one paragraph per line; read further there when an excerpt is not enough). The table of contents of this commentary is toc.md, and toc-notes.md gives the source line where each entry starts.

## Rules for a right placement
1. The root lines go where the commentary itself gives those words. Verse lines in the commentary: above the first of them. Words woven into prose: above the sentence that gives them, or above the short lead-in (the question, "ཞེ་ན།", "འདིར་བཤད་པ།") that introduces them. If the commentary first gives the whole stanza and later only re-cites words to gloss them ("... ཞེས་བྱ་བ་ནི"), the first full giving is the place, not the gloss.
2. An insertion point must be at the start of a source line or right after a shad (། ༎ ༑; after final ག ཀ ཤ the shad is normally omitted and a space follows). Never inside a clause.
3. Check against the table of contents: a passage about a new topic comes after the sentence that closes the previous topic, and not before the section it belongs to.
4. Lines of one root verse that are given or explained in two separate places are split into separate units; lines given together stay together. Every root line of the verse is in exactly one unit, units are consecutive lines in root order, and positions never go backwards.
5. Chapter-closing root lines (… ལེའུ་སྟེ་…) go above the commentary's own matching chapter-closing sentence. A root line that the commentary never takes up: give the position of the previous unit of the same verse or the previous verse, confidence L, note "not found".

## Output
Write fix-K.tsv in the same folder. Include ONLY verses you change or are unsure about. For each such verse give ALL its units (they replace the proposal for that verse), one per row, tab-separated:
id <TAB> first line <TAB> last line <TAB> commentary line (e.g. L945) <TAB> anchor <TAB> confidence (H, M, L) <TAB> short note
anchor = 15 to 45 characters copied EXACTLY from source-snapshot.md: the text that will FOLLOW the inserted passage. It must be at the start of that line or immediately after a shad plus spaces.

Final reply only: how many verses you changed, the L and M rows (id, lines, one-line reason), anything that looks wrong in toc.md, and whether you read every block (say plainly if not).
