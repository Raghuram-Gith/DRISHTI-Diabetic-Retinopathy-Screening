function grading = preliminary_dr_grading(analysis, quality)
%PRELIMINARY_DR_GRADING Explainable rule-based demo triage; not clinical grading.
burden = 800 * analysis.brightCandidateFraction + 600 * analysis.darkCandidateFraction;
if burden < 0.30, level = 0;
elseif burden < 0.75, level = 1;
elseif burden < 1.50, level = 2;
elseif burden < 2.50, level = 3;
else, level = 4;
end
names = ["No DR", "Mild NPDR", "Moderate NPDR", "Severe NPDR", "Proliferative DR"];
confidence = min(0.85, 0.45 + min(burden, 3)/8);
if quality.status == "BORDERLINE", confidence = max(0.20, confidence - 0.15); end
grading = struct("level", level, "label", names(level+1), "referable", level >= 2, ...
    "confidence", confidence, "burdenScore", burden, "method", "Unvalidated lesion-candidate heuristic");
end
