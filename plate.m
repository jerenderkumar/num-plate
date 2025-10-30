function SimpleNumberPlateApp
    % SIMPLE NUMBER PLATE DETECTION USING MATLAB
    % Karunya Institute of Technology and Sciences

    fig = uifigure('Name', 'Number Plate Detection', 'Position', [200 200 900 500]);

    % Title
    uilabel(fig, 'Text', 'Automatic Number Plate Detection System', ...
        'FontSize', 16, 'FontWeight', 'bold', 'Position', [250 460 400 22]);
    uilabel(fig, 'Text', 'Karunya Institute of Technology and Sciences', ...
        'FontAngle', 'italic', 'Position', [320 440 400 22]);

    % Axes for images
    ax1 = uiaxes(fig, 'Position', [70 180 350 200]);
    title(ax1, 'Original Image');
    ax2 = uiaxes(fig, 'Position', [500 180 350 200]);
    title(ax2, 'Detected Plate');

    % Buttons
    btnUpload = uibutton(fig, 'push', 'Text', 'Upload Image', 'Position', [100 100 120 35]);
    btnDetect = uibutton(fig, 'push', 'Text', 'Detect Plate', 'Position', [250 100 120 35]);
    btnReset  = uibutton(fig, 'push', 'Text', 'Reset', 'Position', [400 100 120 35]);
    btnExit   = uibutton(fig, 'push', 'Text', 'Exit', 'Position', [550 100 120 35]);

    % Output field
    uilabel(fig, 'Text', 'Detected Number:', 'Position', [200 50 120 22]);
    txtResult = uieditfield(fig, 'text', 'Position', [320 50 250 22]);

    % Status
    status = uilabel(fig, 'Text', 'Status: Waiting...', 'Position', [200 20 400 22]);

    % Variable to hold image
    img = [];

    % Button functions
    btnUpload.ButtonPushedFcn = @(~,~) uploadImage();
    btnDetect.ButtonPushedFcn = @(~,~) detectPlate();
    btnReset.ButtonPushedFcn  = @(~,~) resetApp();
    btnExit.ButtonPushedFcn   = @(~,~) close(fig);

    % ---- FUNCTIONS ----
    function uploadImage()
        [file, path] = uigetfile({'*.jpg;*.png;*.jpeg'}, 'Select an image');
        if isequal(file,0)
            status.Text = 'Status: No image selected';
            return;
        end
        imgPath = fullfile(path, file);
        img = imread(imgPath);
        imshow(img, 'Parent', ax1);
        status.Text = 'Status: Image uploaded successfully';
    end

    function detectPlate()
        if isempty(img)
            status.Text = 'Status: Please upload an image first';
            return;
        end
        try
            % Convert to gray
            gray = rgb2gray(img);
            edges = edge(gray, 'Canny');
            se = strel('rectangle', [5 15]);
            dilated = imdilate(edges, se);
            stats = regionprops(dilated, 'BoundingBox', 'Area');
            boxes = cat(1, stats.BoundingBox);
            areas = cat(1, stats.Area);
            [~, idx] = max(areas);
            plate = imcrop(img, boxes(idx,:));
            imshow(plate, 'Parent', ax2);

            % Enhance and OCR
            grayPlate = rgb2gray(plate);
            grayPlate = imadjust(grayPlate);
            bw = imbinarize(grayPlate);
            if mean(bw(:)) > 0.5
                bw = imcomplement(bw);
            end
            bw = medfilt2(bw, [3 3]);

            result = ocr(bw, 'CharacterSet', 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789');
            textDetected = upper(regexprep(result.Text, '[^A-Z0-9]', ''));   % clean non-text
textDetected = erase(textDetected, 'V');                         % remove stray V
textDetected = strtrim(textDetected);                            % trim spaces
txtResult.Value = textDetected;0x
            status.Text = ['Status: Detected - ' textDetected];
        catch
            status.Text = 'Status: Error during detection';
        end
    end

    function resetApp()
        cla(ax1); cla(ax2);
        txtResult.Value = '';
        status.Text = 'Status: Reset done';
    end
end
