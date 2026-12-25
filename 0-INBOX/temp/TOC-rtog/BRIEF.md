# Task: find the section structure that the Tarkajvala states in its own words

Vault: C:/Users/LENOVO/Obside/Blaze-of-Reasoning-rails  (paths below are relative to it)
Work dir: 0-INBOX/temp/TOC-rtog/   There is NO python; use perl/grep and the Read/Write tools. Never edit anything under 1-SOURCES. Do not open other texts or vaults.
Text: the Tibetan translation of Bhaviveka's auto-commentary (dbu ma'i snying po'i 'grel pa rtog ge 'bar ba). It quotes its root verses and explains them. It has no numbered sa bcad. Eleven chapters; chapter colophons at lines 268 (ch1), 384 (ch2), 3552 (ch3), 4969 (ch4), 5977 (ch5), 6430 (ch6), 6703 (ch7), 7479 (ch8), 9670 (ch9), 9798 (ch10), 9864 (ch11).
Your part: read/pK.txt ("N| text", N = source line number; "N+ text" continues the same line). K is given in your prompt.
Read ALL of your file in order, in portions (about 60 rows; fewer if a portion is refused as too large). No skimming or sampling. Use only the words of this text: NO outside knowledge of how scholars outline it, NO invented headings.

The user's rule for the table of contents: take only the divisions the text itself states, with its own wording; never invent headings.

## What to record — parts/pK.tsv, one row per place, in text order, TAB separated
level <TAB> class <TAB> N <TAB> cue <TAB> title <TAB> evidence
- class A = the text explicitly announces or marks the section: "ད་ནི་…" / "དེ་ནས་…" + "… བརྗོད་པར་བྱའོ / བསྟན་པར་བྱ་སྟེ / བརྟག་པར་བྱའོ / དགག་པར་བྱའོ" opening a new topic; a topic declared finished and the next one named; an announced list of N topics that are then treated one after another (record each treated one).
- class B = a clear new major section where the text does not announce it but names the topic at its opening (for example the start of the examination of a particular school or of a particular thing, which then runs for several verses).
- A section is a topic that runs over several verses or paragraphs. Do NOT record: a transition that only introduces the next verse or the next single argument, individual objections and replies inside a debate, inline doctrinal lists that are only content, quotations.
- level: 1 = directly under the chapter, 2 = inside the level-1 section before it, 3 = inside level 2. A level-2 row needs a level-1 row above it in the same chapter. Do not give rows for the chapter itself. If your file starts in the middle of a chapter, judge the level from the text and say so in the notes.
- N = source line, cue = exact snippet (10-40 characters) copied from that line where the section opens; it must start at the line start or right after a shad or a space.
- title = a contiguous string copied VERBATIM from the text that names the topic (from the announcement or the opening), as short as still names it, ending in a shad: after ང write "ང་།"; after ག ཀ ཤ (incl. with vowel) write nothing; otherwise "།". Never paraphrase or add words.
- evidence = one short English line: why this is a section and where it ends if the text says so.
Write the file progressively. Then check with perl that every cue occurs on line N and every title (minus final shad/tsheg) occurs in the text (ignoring spaces and line breaks).

Also write parts/pK-notes.md: doubtful places, and where your file starts in the middle of a section, what that section is. Reply ONLY with: number of A rows, number of B rows, whether you read every row, and the main doubts in a few lines.
