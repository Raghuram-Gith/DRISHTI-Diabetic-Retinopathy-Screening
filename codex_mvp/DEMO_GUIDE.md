# DRISHTI Demo Guide

## Start the live demonstration

1. Open MATLAB R2026a and make sure the `codex_mvp` folder is available in MATLAB Drive.
2. Run these commands in the MATLAB Command Window:

```matlab
cd('/MATLAB Drive/DRISHTI/codex_mvp')
addpath(genpath(pwd))
demo_drishti
```

3. Select a `.jpg`, `.jpeg`, or `.png` fundus image in the file picker.
4. The launcher runs the existing pipeline, prints a concise summary, opens the HTML report, and shows the saved presentation-summary image.

## What to explain while it runs

> DRISHTI is a research prototype for preliminary diabetic-retinopathy screening. It performs image-quality assessment, enhancement, retinal analysis, preliminary grading, and visual evidence generation. Results are unvalidated and are not a clinical diagnosis.

Walk through the pipeline in this order:

1. **Input fundus image** — a retinal image is selected.
2. **Image quality** — the prototype checks field coverage, sharpness, brightness, and illumination. Poor images are rejected with recapture guidance.
3. **Enhancement** — only borderline-quality images receive CLAHE, illumination normalization, and light denoising.
4. **Retinal analysis** — the MVP shows vessel evidence and candidate bright/dark regions.
5. **Preliminary DR triage** — the current result is a transparent, rule-based prototype heuristic.
6. **Evidence overlay and report** — red/yellow/blue overlays make the processing evidence visible for human review.

## How to describe the result

- The DR grade is a **preliminary, unvalidated heuristic**, not a diagnosis.
- “Referable” is a prototype triage flag that indicates the case should receive human review; it is not a final referral decision.
- “Prototype heuristic confidence” is not clinical probability, diagnostic certainty, accuracy, or validated confidence.
- The lesion-candidate burden is a processing heuristic, not confirmed lesion detection.
- The evidence overlay is **not Grad-CAM**.

## Important limitations to mention

- This system is a research/demo prototype, not a clinically deployed device.
- No clinical accuracy, sensitivity, specificity, AUC, or validated performance is claimed.
- The system does not replace an ophthalmologist or qualified human reviewer.
- Images rejected by quality assessment should be recaptured or replaced.
- All thresholds and grading outputs require proper dataset-based validation before clinical interpretation.
