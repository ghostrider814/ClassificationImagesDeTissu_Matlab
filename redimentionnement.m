function redimentionnement(inputFolder, outputFolder, width, height)
% Redimensionne toutes les images d'un dossier et les enregistre dans un autre.
%
% inputFolder : chemin vers le dossier source
% outputFolder : chemin vers le dossier destination
% width, height : dimensions de redimensionnement

    if ~exist(outputFolder, 'dir')
        mkdir(outputFolder);
    end

    imageFiles = dir(fullfile(inputFolder, '*.*'));
    validExtensions = {'.jpg', '.jpeg', '.png', '.bmp', '.tif', '.tiff'};

    for k = 1:length(imageFiles)
        [~, ~, ext] = fileparts(imageFiles(k).name);
        if ismember(lower(ext), validExtensions)
            inputPath = fullfile(inputFolder, imageFiles(k).name);
            img = imread(inputPath);

            resizedImg = imresize(img, [height, width]);

            outputPath = fullfile(outputFolder, imageFiles(k).name);
            imwrite(resizedImg, outputPath);

            fprintf('Image enregistrée : %s\n', outputPath);
        end
    end
end
