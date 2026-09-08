function analysis = basic_retinal_analysis(rgb)
%BASIC_RETINAL_ANALYSIS Analyze loaded image data; it does not load file paths.
rgb = validate_rgb_image(rgb, "basic_retinal_analysis");
rgb = im2uint8(rgb);
green = im2double(rgb(:,:,2));
fov = imfill(green > 0.06, "holes");
fov = bwareaopen(fov, round(numel(fov)*0.01));
contrastGreen = adapthisteq(green, "NumTiles", [8 8], "ClipLimit", 0.01);
vesselResponse = imtophat(contrastGreen, strel("disk", 7, 0));
vesselMask = vesselResponse > graythresh(vesselResponse(fov)) * 0.75;
vesselMask = bwareaopen(vesselMask & fov, 20);

discResponse = imgaussfilt(im2double(rgb(:,:,1)), 8) + imgaussfilt(green, 8);
discResponse(~fov) = -Inf;
[~, idx] = max(discResponse(:));
[discY, discX] = ind2sub(size(discResponse), idx);

bright = imtophat(contrastGreen, strel("disk", 12, 0)) > 0.20;
dark = imbothat(contrastGreen, strel("disk", 8, 0)) > 0.12;
discMask = false(size(fov));
[x, y] = meshgrid(1:size(fov,2), 1:size(fov,1));
discMask((x-discX).^2 + (y-discY).^2 < (min(size(fov))/12)^2) = true;
exudateCandidates = bwareaopen(bright & fov & ~discMask, 8);
hemorrhageCandidates = bwareaopen(dark & fov & ~discMask & ~vesselMask, 6);
analysis = struct("fovMask", fov, "vesselMask", vesselMask, "opticDisc", [discX discY], ...
    "exudateCandidates", exudateCandidates, "hemorrhageCandidates", hemorrhageCandidates, ...
    "vesselFraction", nnz(vesselMask)/max(nnz(fov),1), ...
    "brightCandidateFraction", nnz(exudateCandidates)/max(nnz(fov),1), ...
    "darkCandidateFraction", nnz(hemorrhageCandidates)/max(nnz(fov),1));
end
