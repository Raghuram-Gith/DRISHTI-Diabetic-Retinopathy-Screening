# DRISHTI — MATLAB MVP

This is a demonstrable, **non-clinical** vertical prototype:

`fundus image → quality → conditional enhancement → retinal evidence → preliminary heuristic triage → evidence map → HTML report`

## Image-input convention

`run_drishti_mvp(imagePath)` is the public file-path entry point. It reads
the image exactly once, then passes in-memory RGB image data to quality,
enhancement, analysis, and explainability modules. Do not pass a filename to
`assess_fundus_quality` or the other processing modules; they intentionally
reject paths with a clear error so accidental path/image mismatches cannot
silently reach image-processing functions.

For an auditable quality-gate diagnosis on a real image, run:

```matlab
diagnostics = diagnose_fundus_quality("data/raw/example.jpg")
```

It reports the MVP's primary focus measure—mean gradient magnitude inside the
retinal-field mask, in uint8 units with a demo-only threshold of 6—along with
the secondary normalized Laplacian-variance diagnostic, field/mask coverage,
brightness, the decision, and all explicitly demo-only thresholds.

## Run in MATLAB

1. Install/enable Image Processing Toolbox.
2. Put at least one de-identified fundus image in `data/raw/` (the image is not included in this repository).
3. In MATLAB, open this folder and run:

```matlab
run_drishti_mvp("data/raw/example.jpg")
```

Before using a real image, verify that the toolbox functions and module wiring work in your MATLAB installation:

```matlab
addpath("tests"); smoke_test_drishti
```

Results are written to `results/<timestamp>/`. Open `screening_report.html` for the presentation report.

## Honest scope

The DR result is a transparent, threshold-based **preliminary demo heuristic**, not a trained or validated clinical classifier. The evidence map is a lesion/evidence overlay, not Grad-CAM. Replace `stage3_grading/preliminary_dr_grading.m` and `stage4_explainability/build_evidence_map.m` with a validated model and Grad-CAM after the pipeline is working.
