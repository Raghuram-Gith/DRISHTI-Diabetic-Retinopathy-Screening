% DEMO_DRISHTI Reliable launcher for the DRISHTI MATLAB MVP presentation.
% Research/demo prototype only. Outputs are unvalidated and not a diagnosis.

projectRoot = fileparts(mfilename("fullpath"));
addpath(genpath(projectRoot));

requiredFunctions = {"run_drishti_mvp", "assess_fundus_quality", ...
    "enhance_fundus", "basic_retinal_analysis", "preliminary_dr_grading", ...
    "build_evidence_map", "write_screening_report", "show_mvp_results"};
missingFunctions = requiredFunctions(cellfun(@(name) exist(name, "file") ~= 2, requiredFunctions));
if ~isempty(missingFunctions)
    fprintf(2, "\nDRISHTI demo cannot start. Missing required function(s): %s\n", strjoin(missingFunctions, ", "));
    fprintf(2, "Run this script from the codex_mvp folder after addpath(genpath(pwd)).\n");
    return
end

[fileName, folderName] = uigetfile({"*.jpg;*.jpeg;*.png", "Fundus images (*.jpg, *.jpeg, *.png)"}, ...
    "DRISHTI — Select a fundus image");
if isequal(fileName, 0)
    fprintf("\nDRISHTI demo cancelled. No image was selected.\n");
    return
end

imagePath = string(fullfile(folderName, fileName));
fprintf("\n============================================================\n");
fprintf("DRISHTI — MATLAB MVP live demonstration\n");
fprintf("Research/demo prototype only; not a clinical diagnosis.\n");
fprintf("Selected image: %s\n", imagePath);
fprintf("============================================================\n");

try
    % The existing public entry point owns the complete processing pipeline.
    result = run_drishti_mvp(imagePath);
catch exception
    report_unexpected_error(exception, "pipeline");
    return
end

if isfield(result, "message")
    fprintf("\nDRISHTI quality result: %s\n", result.quality.status);
    fprintf("Image rejected: %s\n", result.message);
    fprintf("Please recapture or replace the image before attempting preliminary screening.\n");
    open_report_if_available(result.outputDir);
    return
end

fprintf("\nDRISHTI preliminary screening summary\n");
fprintf("Image name: %s\n", fileName);
fprintf("Image quality: %s\n", result.quality.status);
fprintf("Preliminary DR grade: Level %d — %s\n", result.grading.level, result.grading.label);
if result.grading.referable
    referableText = "Referable by prototype heuristic — prioritize human review / possible referral";
else
    referableText = "Non-referable by prototype heuristic — human review remains required";
end
fprintf("Referable status: %s\n", referableText);
fprintf("Prototype heuristic confidence (unvalidated): %.1f%%\n", 100 * result.grading.confidence);
fprintf("Output directory: %s\n", result.outputDir);
fprintf("Note: preliminary grading, evidence candidates, and heuristic confidence are unvalidated.\n");
fprintf("This system is not intended for clinical diagnosis.\n");

open_report_if_available(result.outputDir);
show_summary_if_available(result.outputDir);

function open_report_if_available(outputDir)
reportPath = fullfile(outputDir, "screening_report.html");
if isfile(reportPath)
    fprintf("Opening screening report: %s\n", reportPath);
    try
        web(reportPath, "-browser");
    catch exception
        report_unexpected_error(exception, "report opening");
    end
else
    fprintf(2, "Screening report was not found: %s\n", reportPath);
end
end

function show_summary_if_available(outputDir)
summaryPath = fullfile(outputDir, "05_presentation_summary.png");
if isfile(summaryPath)
    try
        summaryImage = imread(summaryPath);
        figure("Name", "DRISHTI — Presentation Summary", "Color", "w", "Position", [100 100 1600 900]);
        imshow(summaryImage);
        title("DRISHTI — Presentation Summary (research/demo prototype)", "FontSize", 18, "FontWeight", "bold");
    catch exception
        report_unexpected_error(exception, "presentation-summary display");
    end
else
    fprintf(2, "Presentation summary image was not found: %s\n", summaryPath);
end
end

function report_unexpected_error(exception, context)
assignin("base", "drishtiDemoError", exception);
fprintf(2, "\nDRISHTI encountered an unexpected %s error.\n", context);
fprintf(2, "[%s] %s\n", exception.identifier, exception.message);
fprintf(2, "Full MATLAB error details were saved as drishtiDemoError in the base workspace.\n");
fprintf(2, "For debugging, run: getReport(drishtiDemoError, 'extended')\n");
end
