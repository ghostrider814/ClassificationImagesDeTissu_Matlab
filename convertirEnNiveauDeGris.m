function convertirEnNiveauDeGris(inputFolder, outputFolder)
% Convertit toutes les images couleur d'un dossier en niveaux de gris
% et les enregistre dans un autre dossier.
%
% Input:
%   inputFolder  - Chemin vers le dossier contenant les images couleur
%   outputFolder - Chemin où enregistrer les images en niveaux de gris

    if ~exist(outputFolder, 'dir')
        mkdir(outputFolder);
    end

    % Lire les images .jpg (tu peux ajouter d'autres extensions si besoin)
    imageFiles = dir(fullfile(inputFolder, '*.jpg'));

    for i = 1:length(imageFiles)
        imgPath = fullfile(inputFolder, imageFiles(i).name);
        img = imread(imgPath);

        if size(img, 3) == 3
            grayImg = rgb2gray(img);
        else
            grayImg = img; % Déjà en niveaux de gris
        end

        outputName = fullfile(outputFolder, imageFiles(i).name);
        imwrite(grayImg, outputName);

        fprintf('✅ %s convertie et enregistrée.\n', imageFiles(i).name);
    end

    fprintf('🎉 Conversion terminée. Images enregistrées dans : %s\n', outputFolder);
end
