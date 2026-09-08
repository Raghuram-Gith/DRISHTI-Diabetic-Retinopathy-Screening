function result = run_drishti_mvp(imagePath)
%RUN_DRISHTI_MVP Execute the minimum viable DRISHTI screening pipeline.
% This prototype is for demonstration and must not be used for diagnosis.
% imagePath is the only file-path input in the processing pipeline. This
% function reads it once; all downstream modules receive image data.

arguments
    imagePath (1,1) string
end

assert(isfile(imagePath), "DRISHTI:MissingImage", "Image not found: %s", imagePath);
addpath(genpath(fileparts(mfilename("fullpath"))));

original = imread(imagePath); % The pipeline's single image-file read.
quality = assess_fundus_quality(original);
outDir = fullfile("results", "run_" + string(datetime("now", "Format", "yyyyMMdd_HHmmss")));
mkdir(outDir);
imwrite(original, fullfile(outDir, "01_original.png"));

if quality.status == "UNGRADABLE"
    result = struct("quality", quality, "message", quality.recaptureMessage, "outputDir", outDir);
    write_screening_report(result, imagePath, outDir);
    fprintf("Image rejected: %s\n", quality.recaptureMessage);
    return
end

enhanced = enhance_fundus(original, quality.status == "BORDERLINE");
analysis = basic_retinal_analysis(enhanced);
grading = preliminary_dr_grading(analysis, quality);
explanation = build_evidence_map(enhanced, analysis);

imwrite(enhanced, fullfile(outDir, "02_enhanced.png"));
imwrite(uint8(255 * analysis.vesselMask), fullfile(outDir, "03_vessels.png"));
imwrite(explanation.overlay, fullfile(outDir, "04_evidence_overlay.png"));

result = struct("quality", quality, "analysis", analysis, "grading", grading, ...
    "explanation", explanation, "outputDir", outDir);
write_screening_report(result, imagePath, outDir);
show_mvp_results(original, enhanced, analysis, explanation, grading, quality, outDir);
fprintf("DRISHTI MVP complete. Report: %s\n", fullfile(outDir, "screening_report.html"));
end
