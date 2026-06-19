function normalisation(inputFolder, outputFolder)
% Normalise les pixels des images d'un dossier entre 0 et 1
% pour compatibilité avec les algorithmes de machine learning.
%
% inputFolder : dossier source des images
% outputFolder : dossier pour enregistrer les images normalisées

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

            % Conversion en double et normalisation [0,1]
            imgNorm = im2double(img);

            % Pour sauvegarder, on remultiplie par 255 et on convertit en uint8
            % sinon les images seront enregistrées en 16-bit ou en double, ce qui peut poser problème.
            imgToSave = im2uint8(imgNorm);

            outputPath = fullfile(outputFolder, imageFiles(k).name);
            imwrite(imgToSave, outputPath);

            fprintf('Image normalisée enregistrée : %s\n', outputPath);
        end
    end
end
