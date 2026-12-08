# DRISHTI – Diabetic Retinopathy Screening

**DRISHTI (Diabetic Retinopathy Intelligent Screening with Human-in-the-loop Trust Interface)** is a MATLAB-based research prototype exploring an AI-assisted workflow for diabetic retinopathy screening using retinal fundus images.

The project aims to support preliminary screening through image-quality assessment, image enhancement, retinal analysis, preliminary DR assessment, and explainability.

> **Disclaimer:** DRISHTI is an academic research prototype. It is not a clinically validated diagnostic system and does not replace examination or diagnosis by a qualified ophthalmologist.

## Project Pipeline

Fundus Image → Image Quality Assessment → Image Enhancement → Retinal Analysis → Preliminary DR Assessment → Explainability → Screening Report

## Dataset

This project uses the **Indian Diabetic Retinopathy Image Dataset (IDRiD)**.

- Total grading images: 516
- Training images: 413
- Testing images: 103
- Dataset includes expert grading labels and retinal annotations.

**Dataset source:**  
https://idrid.grand-challenge.org/Data/

**Dataset citation:**  
Porwal et al., *Indian Diabetic Retinopathy Image Dataset (IDRiD): A Database for Diabetic Retinopathy Screening Research*, Data, 2018.

Please refer to the original dataset page for licensing and attribution requirements.

## Project Structure

```text
DRISHTI/
│
├── codex_mvp/
│   └── MATLAB prototype files
│
├── README.md
└── .gitignore
```

## Running the MATLAB Prototype

1. Open MATLAB or MATLAB Online.
2. Open the project folder.
3. Run the following commands in the MATLAB Command Window:

```matlab
cd('/MATLAB Drive/DRISHTI/codex_mvp')
addpath(genpath(pwd))
demo_drishti
```

## Technologies

- MATLAB
- MATLAB Image Processing tools
- Image enhancement and retinal image analysis techniques

Update this list to reflect the actual toolboxes and models used in the implementation.

## Current Implementation

Refer to the MATLAB prototype in `codex_mvp/` for the available demonstration workflow.

Features that are incomplete or planned should be clearly identified rather than presented as completed or validated.

## Future Scope

- Improved retinal lesion detection.
- More robust explainability and visual evidence.
- Evaluation on independent retinal image datasets.
- Further validation with ophthalmologists.
- Screening workflow and healthcare capacity simulation.

## Medical Disclaimer

This project is intended for educational and research purposes only. It is not intended for clinical diagnosis, treatment decisions, or independent medical use.

## Acknowledgement

We acknowledge the creators of the IDRiD dataset for making retinal fundus images and annotations available for diabetic retinopathy research.
