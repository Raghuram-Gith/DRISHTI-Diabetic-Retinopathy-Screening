function explanation = build_evidence_map(rgb, analysis)
%BUILD_EVIDENCE_MAP Overlay evidence on loaded image data; replace with Grad-CAM after training.
rgb = validate_rgb_image(rgb, "build_evidence_map");
overlay = im2double(rgb);
red = analysis.hemorrhageCandidates;
yellow = analysis.exudateCandidates;
blue = bwperim(analysis.vesselMask);
redColor = [1 0.05 0.05];
yellowColor = [1 0.9 0.05];
blueColor = [0.05 0.55 1];
for c = 1:3
    channel = overlay(:,:,c);
    channel(red) = redColor(c);
    channel(yellow) = yellowColor(c);
    channel(blue) = blueColor(c);
    overlay(:,:,c) = channel;
end
overlay = im2uint8(overlay);
explanation = struct("overlay", overlay, "legend", ...
    "Red: dark-lesion candidates; yellow: bright-lesion candidates; blue: vessel evidence. Not Grad-CAM.");
end
