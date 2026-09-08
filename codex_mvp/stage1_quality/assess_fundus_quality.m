function quality = assess_fundus_quality(rgb)
%ASSESS_FUNDUS_QUALITY Assess loaded image data; it does not load file paths.
rgb = validate_rgb_image(rgb, "assess_fundus_quality");
thresholds = quality_thresholds();
grayNative = rgb2gray(rgb);
gray = im2double(grayNative);
green = im2double(rgb(:,:,2));

fovMask = imfill(green > 0.06, "holes");
fovMask = bwareaopen(fovMask, round(numel(fovMask) * 0.01));
fieldCoverage = nnz(fovMask) / numel(fovMask);
focusMask = imerode(fovMask, strel("disk", 15, 0));
if nnz(focusMask) < 0.10 * numel(fovMask), focusMask = fovMask; end
laplacian = imfilter(gray, [0 1 0; 1 -4 1; 0 1 0], "replicate");
% Measure only within retina. Black pixels outside the FOV otherwise dilute
% the focus metric and can falsely reject a well-focused fundus image.
focusValues = laplacian(focusMask);
if isempty(focusValues), focusValues = laplacian(:); end
focusScore = var(focusValues);
inside = green(focusMask);
if isempty(inside), inside = green(:); end
illuminationStd = std(inside);
illuminationMean = mean(inside);
gradientNative = imgradient(grayNative);
gradientInside = gradientNative(focusMask);
if isempty(gradientInside), gradientInside = gradientNative(:); end
focusSharpness = mean(gradientInside);

% Deliberately conservative demo thresholds; tune only on labeled validation data.
if fieldCoverage < thresholds.minimumFieldCoverage
    status = "UNGRADABLE"; recapture = "Insufficient retinal field — reposition the camera and recapture.";
elseif focusSharpness < thresholds.minimumFocusSharpness
    status = "UNGRADABLE"; recapture = "Image too blurry — hold the camera steady and recapture.";
elseif illuminationMean < thresholds.minimumIlluminationMean || illuminationMean > thresholds.maximumIlluminationMean || illuminationStd < thresholds.minimumIlluminationStd
    status = "UNGRADABLE"; recapture = "Illumination is inadequate — adjust camera alignment and recapture.";
elseif illuminationMean < thresholds.borderlineMinimumIlluminationMean || illuminationMean > thresholds.borderlineMaximumIlluminationMean
    status = "BORDERLINE"; recapture = "Borderline quality — enhancement applied; clinician review advised.";
else
    status = "GOOD"; recapture = "Image is adequate for preliminary automated screening.";
end
quality = struct("status", status, "focusSharpness", focusSharpness, "focusScore", focusScore, "illuminationMean", illuminationMean, ...
    "illuminationStd", illuminationStd, "fieldCoverage", fieldCoverage, "recaptureMessage", recapture, ...
    "thresholds", thresholds, "focusMaskCoverage", nnz(focusMask)/numel(focusMask), ...
    "focusPixelCount", nnz(focusMask), "focusScoreUint8Equivalent", focusScore * 255^2, ...
    "brightnessGrayFullImageUint8", mean(grayNative(:)), ...
    "brightnessGreenInsideFieldUint8", illuminationMean * 255, ...
    "gradientSharpnessFullImageUint8", mean(gradientNative(:)), ...
    "gradientSharpnessInsideFieldUint8", mean(gradientInside));
end

function thresholds = quality_thresholds()
% These are demo-only constants. They require calibration on representative,
% labeled quality data before any clinical or deployment interpretation.
thresholds = struct("minimumFieldCoverage", 0.35, ...
    "minimumFocusSharpness", 6.0, ...
    "minimumIlluminationMean", 0.10, "maximumIlluminationMean", 0.88, ...
    "minimumIlluminationStd", 0.025, ...
    "borderlineMinimumIlluminationMean", 0.18, ...
    "borderlineMaximumIlluminationMean", 0.75);
end
