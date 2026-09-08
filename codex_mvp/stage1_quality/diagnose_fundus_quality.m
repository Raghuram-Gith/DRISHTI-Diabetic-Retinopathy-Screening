function diagnostics = diagnose_fundus_quality(imagePath)
%DIAGNOSE_FUNDUS_QUALITY Report auditable quality metrics for one image file.
% This is a diagnostic aid for the demo-only quality gate, not clinical QA.

arguments
    imagePath (1,1) string
end

assert(isfile(imagePath), "DRISHTI:MissingImage", "Image not found: %s", imagePath);
root = fileparts(fileparts(mfilename("fullpath")));
addpath(genpath(root));
imageData = imread(imagePath);
quality = assess_fundus_quality(imageData);

diagnostics = struct("imagePath", imagePath, "imageClass", class(imageData), ...
    "imageSize", size(imageData), "quality", quality);

fprintf("DRISHTI quality diagnostics (demo-only, unvalidated thresholds)\n");
fprintf("Image: %s | class: %s | size: %s\n", imagePath, class(imageData), mat2str(size(imageData)));
fprintf("Field coverage: %.4f (minimum %.4f); focus-mask coverage: %.4f (%d pixels)\n", ...
    quality.fieldCoverage, quality.thresholds.minimumFieldCoverage, quality.focusMaskCoverage, quality.focusPixelCount);
fprintf("PRIMARY focus (mean gradient inside retinal field): %.3f (minimum %.3f, uint8 scale)\n", ...
    quality.focusSharpness, quality.thresholds.minimumFocusSharpness);
fprintf("Gradient comparison: %.3f full image; %.3f inside retinal field (uint8 scale)\n", ...
    quality.gradientSharpnessFullImageUint8, quality.gradientSharpnessInsideFieldUint8);
fprintf("Secondary diagnostic only — normalized Laplacian variance: %.8f (%.3f uint8-equivalent squared units)\n", ...
    quality.focusScore, quality.focusScoreUint8Equivalent);
fprintf("Brightness: %.3f full grayscale; %.3f green inside field (uint8 scale)\n", ...
    quality.brightnessGrayFullImageUint8, quality.brightnessGreenInsideFieldUint8);
fprintf("Illumination: mean %.4f, std %.4f (normalized; ungradable mean < %.2f or > %.2f, std < %.3f; borderline mean < %.2f or > %.2f)\n", ...
    quality.illuminationMean, quality.illuminationStd, quality.thresholds.minimumIlluminationMean, ...
    quality.thresholds.maximumIlluminationMean, quality.thresholds.minimumIlluminationStd, ...
    quality.thresholds.borderlineMinimumIlluminationMean, quality.thresholds.borderlineMaximumIlluminationMean);
fprintf("Final status: %s | %s\n", quality.status, quality.recaptureMessage);
end
