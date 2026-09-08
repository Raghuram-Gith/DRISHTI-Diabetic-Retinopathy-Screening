function write_screening_report(result, imagePath, outDir)
%WRITE_SCREENING_REPORT Create a presentation-ready, non-clinical HTML report.
file = fullfile(outDir, "screening_report.html");
fid = fopen(file, "w");
assert(fid > 0, "DRISHTI:ReportWrite", "Cannot create report.");
cleanup = onCleanup(@() fclose(fid));

[~, runId] = fileparts(outDir);
timeStamp = string(datetime("now", "Format", "dd-MMM-yyyy HH:mm:ss"));
inputName = html_escape(string(imagePath));
fprintf(fid, ['<!doctype html><html><head><meta charset="utf-8"><title>DRISHTI screening report</title>' ...
    '<style>body{font-family:Arial,sans-serif;background:#f5f8fb;color:#18212f;max-width:1200px;margin:0 auto;padding:28px;line-height:1.5}' ...
    'h1{margin:0;color:#093a5b;font-size:32px}.subtitle{color:#526372;margin-top:4px}.banner{background:#fff2e8;border-left:6px solid #d85b18;padding:14px 18px;margin:22px 0;border-radius:6px}' ...
    '.pipeline{display:flex;flex-wrap:wrap;gap:8px;padding:0;list-style:none}.pipeline li{background:#e3f0f8;color:#0b4565;padding:8px 12px;border-radius:18px;font-weight:bold;font-size:13px}.pipeline li:not(:last-child):after{content:"  →";margin-left:8px;color:#6b7b88}' ...
    '.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(250px,1fr));gap:14px}.card{background:white;border:1px solid #d7e1e8;border-radius:10px;padding:16px;box-shadow:0 1px 2px #dfe7ec}.card h3{margin:0 0 8px;color:#0b4565}.value{font-size:23px;font-weight:bold;color:#0b4565}.label{font-size:13px;color:#526372}' ...
    '.images{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:16px}.images figure{background:white;border:1px solid #d7e1e8;border-radius:10px;margin:0;padding:10px}.images img{width:100%%;height:auto;display:block}.images figcaption{font-weight:bold;margin-top:7px}.warn{background:#fff8e7;border-left:5px solid #d79a00;padding:12px 16px}.small{font-size:13px;color:#526372}</style></head><body>']);

fprintf(fid, '<h1>DRISHTI</h1><p class="subtitle">Explainable diabetic-retinopathy screening — MATLAB research/demo prototype</p>');
fprintf(fid, '<div class="banner"><b>Important:</b> This report is a research/demo output. It is not a clinical diagnosis, not a validated screening decision, and does not claim clinical performance.</div>');
fprintf(fid, '<h2>Pipeline</h2><ol class="pipeline"><li>INPUT FUNDUS IMAGE</li><li>IMAGE QUALITY</li><li>ENHANCEMENT</li><li>RETINAL ANALYSIS</li><li>PRELIMINARY DR TRIAGE</li><li>EXPLAINABILITY / EVIDENCE</li><li>SCREENING REPORT</li></ol>');
fprintf(fid, '<p class="small">Run: %s &nbsp;|&nbsp; Generated: %s &nbsp;|&nbsp; Input: %s</p>', html_escape(string(runId)), html_escape(timeStamp), inputName);

fprintf(fid, '<h2>Image quality</h2><section class="grid"><div class="card"><h3>Status</h3><div class="value">%s</div><p>%s</p></div>', html_escape(result.quality.status), html_escape(result.quality.recaptureMessage));
fprintf(fid, '<div class="card"><h3>Focus / sharpness</h3><div class="value">%.3f</div><div class="label">Mean gradient inside retinal field; prototype threshold ≥ %.1f (unvalidated)</div></div>', result.quality.focusSharpness, result.quality.thresholds.minimumFocusSharpness);
fprintf(fid, '<div class="card"><h3>Field and illumination</h3><div class="value">%.1f%% field</div><div class="label">Illumination mean %.3f; standard deviation %.3f</div></div></section>', 100*result.quality.fieldCoverage, result.quality.illuminationMean, result.quality.illuminationStd);

if isfield(result, "grading")
    if result.quality.status == "BORDERLINE"
        enhancementText = "Applied: CLAHE, illumination normalization, and light denoising for a borderline-quality image.";
    else
        enhancementText = "Not applied: the image met the prototype quality gate; unnecessary enhancement was avoided.";
    end
    recommendation = "Routine human review";
    referableText = "Non-referable by prototype heuristic";
    if result.grading.referable
        recommendation = "Prioritize ophthalmologist review / possible referral";
        referableText = "Referable by prototype heuristic";
    end
    vesselPercent = 100 * result.analysis.vesselFraction;
    brightPercent = 100 * result.analysis.brightCandidateFraction;
    darkPercent = 100 * result.analysis.darkCandidateFraction;
    fprintf(fid, '<h2>Enhancement and retinal analysis</h2><section class="grid"><div class="card"><h3>Enhancement</h3><p>%s</p></div>', enhancementText);
    fprintf(fid, '<div class="card"><h3>Retinal evidence (heuristic)</h3><p>Vessel-mask fraction: %.2f%%</p><p>Bright-candidate fraction: %.3f%%</p><p>Dark-candidate fraction: %.3f%%</p><p class="small">These are processing outputs and lesion candidates, not confirmed clinical findings.</p></div></section>', vesselPercent, brightPercent, darkPercent);
    fprintf(fid, '<h2>Preliminary DR triage</h2><section class="grid"><div class="card"><h3>Prototype grade</h3><div class="value">%s</div><div class="label">ICDR Level %d — preliminary, unvalidated heuristic</div></div>', html_escape(result.grading.label), result.grading.level);
    fprintf(fid, '<div class="card"><h3>Referable status</h3><div class="value">%s</div><div class="label">Recommendation: %s</div></div>', html_escape(referableText), html_escape(recommendation));
    fprintf(fid, '<div class="card"><h3>Heuristic outputs</h3><p><b>Prototype heuristic confidence (unvalidated):</b> %.1f%%</p><p><b>Lesion-candidate burden heuristic (unvalidated):</b> %.4f</p><p class="small">Neither value is clinical probability, diagnostic certainty, accuracy, or validated confidence.</p></div></section>', 100*result.grading.confidence, result.grading.burdenScore);
    fprintf(fid, '<h2>Visual evidence</h2><section class="images"><figure><img src="01_original.png" alt="Original fundus image"><figcaption>Input fundus image</figcaption></figure><figure><img src="02_enhanced.png" alt="Enhanced fundus image"><figcaption>Quality-gated enhancement output</figcaption></figure><figure><img src="03_vessels.png" alt="Vessel-analysis output"><figcaption>Vessel-analysis output</figcaption></figure><figure><img src="04_evidence_overlay.png" alt="Evidence overlay"><figcaption>Evidence overlay — %s</figcaption></figure></section>', html_escape(result.explanation.legend));
    fprintf(fid, '<h2>Limitations and human review</h2><div class="warn"><ul><li>DR grading is preliminary and unvalidated.</li><li>The evidence overlay is <b>not Grad-CAM</b>.</li><li>Red and yellow regions are heuristic lesion candidates, not confirmed clinical lesions.</li><li>All outputs require qualified human review; this system is not intended for clinical diagnosis.</li><li>No sensitivity, specificity, accuracy, AUC, or clinical performance is claimed.</li></ul></div>');
else
    fprintf(fid, '<h2>Action</h2><div class="warn"><b>Recapture required before automated analysis.</b><p>%s</p></div>', html_escape(result.quality.recaptureMessage));
end
fprintf(fid, '</body></html>');
end

function escaped = html_escape(value)
escaped = string(value);
escaped = replace(escaped, "&", "&amp;");
escaped = replace(escaped, "<", "&lt;");
escaped = replace(escaped, ">", "&gt;");
escaped = replace(escaped, '"', "&quot;");
end
