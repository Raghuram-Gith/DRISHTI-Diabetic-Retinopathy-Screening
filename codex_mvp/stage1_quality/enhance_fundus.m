function enhanced = enhance_fundus(rgb, isBorderline)
%ENHANCE_FUNDUS Enhance loaded image data only; file paths are not accepted.
rgb = validate_rgb_image(rgb, "enhance_fundus");
if ~isBorderline
    enhanced = rgb;
    return
end
rgb = im2uint8(rgb);
hsvImage = rgb2hsv(rgb);
value = adapthisteq(hsvImage(:,:,3), "NumTiles", [8 8], "ClipLimit", 0.012);
background = imopen(value, strel("disk", 25, 0));
normalized = imadjust(value - background + median(background(:)));
hsvImage(:,:,3) = imgaussfilt(normalized, 0.45);
enhanced = hsv2rgb(hsvImage);
enhanced = im2uint8(enhanced);
end
