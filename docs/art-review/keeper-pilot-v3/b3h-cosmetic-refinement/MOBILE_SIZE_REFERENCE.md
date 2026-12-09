# Mobile-size review reference — outputs still pending Phase3

Read-only app reference on December9,2026: keeper_view.gd blob ab21b16480d145810f15e4f684c3061ba9521cff; project.godot blob373bf8dad464728f30a3d94aea863cccd7b839e8. ANDROID_QA.md records the MotoG display720×1600. No device was queried or controlled by the art workstream.

The current pinned Keeper preview requests height176logical and width height×0.8=140.8logical pixels. Project viewport width540, canvas_items/expand. Nominal width scale on the recorded720pxdisplay is720/540=4/3, giving187.73×234.67physical pixels: use an188×235literal full-frame PNG for the review. This is a source-derived nominal target, not a measured live-widget capture. Container/safe-area/display differences still need native validation after artistic approval.

Other source sizes: Sketchbook128×160logical, recovered portrait256×320logical, wardrobe preview272×340logical. Source artwork1024×1280, imported409×512. Final review should include the actual188×235editor target, the source/logical thumbnail targets and large facial crops, all without portrait cropping or stretching. Document whether inputs are source PNGs or actual imported Texture2D pixels; neither is GPU/phone acceptance.

No literal mobile-size output is claimed at this checkpoint. Phase3/final review must render and inspect them before the full goal can complete.
