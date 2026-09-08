function rgb = validate_rgb_image(imageData, callerName)
%VALIDATE_RGB_IMAGE Validate in-memory image data used by DRISHTI modules.
% File paths belong only at the run_drishti_mvp public entry point.

if isstring(imageData) || ischar(imageData)
    error("DRISHTI:ImageDataRequired", ...
        "%s expects loaded image data, not a filename. Use run_drishti_mvp(imagePath) to process a file.", callerName);
end
if ~isnumeric(imageData) && ~islogical(imageData)
    error("DRISHTI:InvalidImageData", "%s requires a numeric image array.", callerName);
end
if ndims(imageData) < 2 || ndims(imageData) > 3 || isempty(imageData)
    error("DRISHTI:InvalidImageData", "%s requires a nonempty 2-D or RGB image array.", callerName);
end

if ndims(imageData) == 2 || size(imageData,3) == 1
    rgb = repmat(imageData(:,:,1), 1, 1, 3);
elseif size(imageData,3) >= 3
    rgb = imageData(:,:,1:3);
else
    error("DRISHTI:InvalidImageData", "%s requires grayscale or at least three color channels.", callerName);
end
end
