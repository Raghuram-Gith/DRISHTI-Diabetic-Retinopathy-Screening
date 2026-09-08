function smoke_test_drishti()
%SMOKE_TEST_DRISHTI Verify image-data modules and the public file-path entry point.
% This is a plumbing test, not an accuracy or clinical-validation test.
root = fileparts(fileparts(mfilename("fullpath")));
addpath(genpath(root));

synthetic = create_synthetic_fundus();

quality = assess_fundus_quality(synthetic);
assert(quality.status ~= "UNGRADABLE", ...
    "Synthetic fundus fixture must satisfy the real quality gate.");
assert(quality.fieldCoverage >= 0.35);
assert(quality.focusSharpness >= quality.thresholds.minimumFocusSharpness);
enhanced = enhance_fundus(synthetic, quality.status == "BORDERLINE");
analysis = basic_retinal_analysis(enhanced);
grading = preliminary_dr_grading(analysis, quality);
explanation = build_evidence_map(enhanced, analysis);

assert(isfield(quality, "status"));
assert(isequal(size(enhanced), size(synthetic)));
assert(isequal(size(analysis.vesselMask), size(synthetic,[1 2])));
assert(ismember(grading.level, 0:4));
assert(isequal(size(explanation.overlay), size(synthetic)));

% The public API accepts a file path. Create a temporary image to verify it
% loads once and passes image data through the complete vertical pipeline.
tempImage = create_temp_png_path();
imwrite(synthetic, tempImage);
fileCleanup = onCleanup(@() delete_if_present(tempImage));
diagnostics = diagnose_fundus_quality(tempImage);
assert(diagnostics.quality.status ~= "UNGRADABLE");
assert(diagnostics.quality.focusPixelCount > 0);
assert(isfield(diagnostics.quality, "thresholds"));
assert(diagnostics.quality.focusSharpness >= diagnostics.quality.thresholds.minimumFocusSharpness);
oldVisible = get(groot, "DefaultFigureVisible");
visibilityCleanup = onCleanup(@() set(groot, "DefaultFigureVisible", oldVisible));
set(groot, "DefaultFigureVisible", "off");
fileResult = run_drishti_mvp(tempImage);
assert(isfield(fileResult, "quality"));
assert(~isfield(fileResult, "message"), "Synthetic file should pass quality and reach the pipeline output.");
assert(isfield(fileResult, "analysis") && isfield(fileResult, "grading") && isfield(fileResult, "explanation"));
assert(isfolder(fileResult.outputDir));
assert(isfile(fullfile(fileResult.outputDir, "screening_report.html")));
assert(isfile(fullfile(fileResult.outputDir, "05_presentation_summary.png")));
% Keep this generated report so a test run remains inspectable; it is saved
% under results/ just like a real MVP run.

expect_path_rejection(synthetic);
fprintf("DRISHTI smoke test passed. Quality status: %s\n", quality.status);
end

function expect_path_rejection(synthetic)
tempImage = create_temp_png_path();
imwrite(synthetic, tempImage);
cleanup = onCleanup(@() delete_if_present(tempImage));
try
    assess_fundus_quality(tempImage);
    error("DRISHTI:TestFailure", "Expected an image-data contract error.");
catch exception
    assert(strcmp(exception.identifier, "DRISHTI:ImageDataRequired"));
end
end

function delete_if_present(filePath)
if isfile(filePath), delete(filePath); end
end

function tempImage = create_temp_png_path()
%TEMPNAME returns a full unique base path; append a PNG extension as char.
% A char vector is accepted by imwrite in MATLAB R2026a and avoids creating
% a string array from mixed [] concatenation.
tempImage = char(string(tempname) + ".png");
end

function synthetic = create_synthetic_fundus()
%CREATE_SYNTHETIC_FUNDUS A sharp, elliptical RGB fixture for pipeline tests.
% It is not intended to represent disease or provide a clinical image; it
% supplies the retinal field, illumination variation, and fine detail the
% real quality module expects before the integration path is exercised.
[x,y] = meshgrid(linspace(-1,1,640), linspace(-1,1,512));
radius = (x/0.94).^2 + (y/0.84).^2;
retina = radius < 1;
radialLight = max(0, 1 - radius);
coarseTexture = 0.035 * sin(13*x + 4*y) .* cos(11*y);
% High-frequency but smoothly modulated texture produces a genuinely sharp
% image for the variance-of-Laplacian focus metric after PNG round-tripping.
fineTexture = 0.14 * sin(210*x + 0.5*sin(5*y)) .* sin(170*y + 0.4*sin(4*x));
vesselLikeTexture = -0.045 * (sin(22*y + 18*x.^2) > 0.90) ...
    - 0.035 * (sin(19*x - 15*y.^2) > 0.93);

green = 0.42 + 0.17*radialLight + coarseTexture + fineTexture + vesselLikeTexture;
red = green + 0.08 + 0.018*sin(9*x - 6*y);
blue = green - 0.10 + 0.014*cos(8*x + 7*y);
synthetic = cat(3, red, green, blue);
synthetic = synthetic .* retina;
synthetic = im2uint8(min(max(synthetic, 0), 1));
end
