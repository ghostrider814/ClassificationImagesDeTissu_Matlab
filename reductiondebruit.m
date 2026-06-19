function reductiondebruit(inputFolder, outputFolder, method)
% Réduit le bruit dans toutes les images d'un dossier et sauvegarde dans un autre.
%
% inputFolder : dossier source des images bruyantes
% outputFolder : dossier pour enregistrer les images débruitées
% method : 'median' ou 'average' (filtre médian ou moyenne)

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

            % Si image couleur, appliquer filtre sur chaque canal
            if size(img,3) == 3
                imgDenoised = zeros(size(img), 'like', img);
                for c = 1:3
                    if strcmp(method, 'median')
                        imgDenoised(:,:,c) = medfilt2(img(:,:,c), [3 3]);
                    elseif strcmp(method, 'average')
                        h = fspecial('average', [3 3]);
                        imgDenoised(:,:,c) = imfilter(img(:,:,c), h, 'replicate');
                    else
                        error('Méthode inconnue. Choisir "median" ou "average".');
                    end
                end
            else
                % Image en niveaux de gris
                if strcmp(method, 'median')
                    imgDenoised = medfilt2(img, [3 3]);
                elseif strcmp(method, 'average')
                    h = fspecial('average', [3 3]);
                    imgDenoised = imfilter(img, h, 'replicate');
                else
                    error('Méthode inconnue. Choisir "median" ou "average".');
                end
            end

            outputPath = fullfile(outputFolder, imageFiles(k).name);
            imwrite(imgDenoised, outputPath);

            fprintf('Image débruitée enregistrée : %s\n', outputPath);
        end
    end
end
