# Christmas Eve artwork handoff

Use the twelve WebPs in [slots](slots/) with the matching slot names in Claude’s a33fa27 gift implementation. The seven envelope and desk files are byte-identical to e3bcc8a. This complete set supersedes the individual Studio deliveries for integration. The original PNG paintings and generation prompts remain in [source](source/).

## Intake

Copy the twelve WebPs to tools/gift/art/ in the gift implementation worktree. Keep the basenames and let Claude’s existing packager resolve the slots. Use the existing script font, live letter, seal and key controls, focus treatment, motion preference, reveal order and generated QR. Keep the post-letter alternative card separate.

- The 1600 × 720 head and foot share the middle’s paper edges at x = 40 and 1560 exclusive. The 1600 × 800 middle repeats vertically. Decoded visible boundary rows match exactly. The greeting clears the flower and the signature clears the lower sprig.
- The 480 × 1200 brass key has genuine alpha around its silhouette and through its bow. Its bow centre is (240,216). Use the existing rotation origin and accessible link.
- The opaque 1240 × 1748 card uses a brass seal stamp and pressed flower. Use the existing A6 portrait template at 100%, with the recipient in the upper quarter and the real 30 mm QR tile below. The proof uses Claude’s draft example.com QR. Generate the delivery QR only from the confirmed destination.

## Evidence

[Mobile study](proofs/mobile-complete.jpg) and [desktop study](proofs/desktop-complete.jpg) show the top, middle, signature, focused key and postcard. Full viewport captures are in the same folder. Prior envelope comparisons remain beside these studies. The small draft footer is part of Claude’s review page.

Rendered and inspected in headless Edge at 412 × 915 and 1440 × 900 CSS pixels. In reduced-motion mode, keyboard Enter opened the seal, kept the reveal hidden during the letter, and turned the focused key to reach the reveal. The letter had no horizontal overflow at either width. The live card retained its SVG QR. Physical phone, printer and camera scanning are outstanding.

The twelve WebPs total 1,926,288 bytes. With Claude’s existing island and logo PNGs, all eleven electronic-page slots plus reveal art total 4,982,019 bytes, counting both desk orientations. The separate card accounts for 205,222 bytes. To reproduce the captures, run completion_review.py with the Studio gift-letter-draft-4 directory and installed Edge executable as arguments.
