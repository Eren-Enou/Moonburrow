# Wisp — centre reflection and local-glow study v2

**Supersedingcheckpoint:**the developerapproved therefinedeffect/glow andauthorizedall3positions. [Three-position status](../../WISP_THREE_POSITION_STATUS.md) recordscompletedtechnicalpreparation. Earlierpendingreview/stoppingpoint statements belowarehistorical;finalrelease/runtime acceptance separate.

December17,2026. **FP3 is approved for development. This new reflection/glow is a review candidate,not an approved three-position integration set.** The developer asked to preserve FP2 andthe original Moonwater painting,andreview this result before preparing all3 positions. That is the stopping point.

Open [before/after andmobile previews](index.html). [Full revised study](WISP-centre-reflection-review-v2.png) is1280×801. [Enlarged detail](WISP-centre-detail-v2.png) is a3× inspection crop,not newly generated native detail. [Validation](validation.json) records exact preservation checks.

## What changed

One painted transparent effect was created with built-in imagegen,using the approved bronze lantern as identity reference andoriginal WISP-02 Moonwater as palette reference only. The effect contains an inverted lantern impression,broken horizontal water bands,restrained warm contact ripples anddownward fade. Its exact original PNG,prompt,input hashes,tool receipt andmodel/seed limitations are retained in art-source/wisp-reflection-v2. No whole new Moonwater background was generated orsubstituted.

The existing lantern painting is unchanged. The previous proof placed its padded canvas bottom aty460,leaving the visible metal base above that line. This study measures the painted alpha bounds instead:the visible base now meets the nominated water contact at640,460. This improves the connection between lantern,glow andreflection. All transforms andopacity are recorded in composite-recipe.json;only the centre was rendered.

Reflection andcontact light are more readable than the previous faint95px reflection. The revised effect uses a160px display field,80% ofgenerated alpha andan upper contact-light anchor measured separately from transparent canvas padding. The lower handle/frame impression remains visible:its strength andamount of ripple breakup are artistic review points,not claimed final motion tuning. At363px,the warm contact andsmall reflection remain visible while the moon retains the larger light footprint.

## Source preservation andapproval

FP3's exact source isreview/celestial/WISP-01_fp3.png,SHA256cde54b409578166c76250c7ac844ca40e3165bdc812e7ee3ae9632f0d59e5448. Its historical folder is retained;approval.json records the subsequent explicit development approval. FP2 remains unchanged andretained,not discarded orsilently altered.

The original tale painting isapproved/wisp/WISP-02_v1.png. Central main4f10a59 also introduced a **different exploration MoonwaterV2**;this study deliberately does not substitute that painting. Its source receipt pins4f10a59 andall4 original image hashes. The existing prepared base/lantern match their Phase II hashes. In the final PNG,allpixels outside the new effect/lantern support remain exactly equal to the original prepared Moonwater base;sky/moon/architecture preservation is explicitly checked.

The native generated effect is saved byte-for-byte. Invisible RGB is cleared only in a display copy before scaling;the generated source itself is untouched. The composite recipe is reproducible using the retained input,without another generation call. No seed reproducibility is claimed. Review images are not exported under runtime assets andhave no Godot import orsaved-ID contract.

## Actual checks andlimits

Verified4 source hashes,2 previous prepared inputs,genuine generated RGBA/partial alpha,water-effect bounds,original scene pixels outside overlay,andthe final PNG hash. Inspected full-size composition and363px preview;the533px preview andbefore/after/detail are included. No actual water shader,motion,UI/GPU,Android,touch,save orperformance test. Claude's current application13a845c was read through Git only;its checkout/device were untouched.

Next:developer reviews this single reflection/glow composition. **Do not prepare the left/centre/right integration set orassume approval of this effect.** After review,refine/split independently replaceable reflection/light layers as needed,register all3 positions against the unchanged scene,check mobile readability andstatic/reduced-motion behavior,andcoordinate cheap water-motion validation withClaude. Approved narrative/activity andfinal release acceptance remain separate.
