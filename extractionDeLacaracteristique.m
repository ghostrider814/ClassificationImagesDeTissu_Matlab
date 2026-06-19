function extractionDeLacaracteristique(dossier_images, fichier_csv)
    % Récupère les fichiers image du dossier
    fichiers = dir(fullfile(dossier_images, '*.jpg')); % Change l'extension si besoin
    if isempty(fichiers)
        error('Aucune image trouvée dans le dossier spécifié.');
    end

    % Initialisation
    donnees = [];
    noms_images = {};
    matieres = {};

    for i = 1:length(fichiers)
        % Chargement image
        chemin_image = fullfile(dossier_images, fichiers(i).name);
        img = imread(chemin_image);

        % Nom et matière
        nom_image = fichiers(i).name;
        underscore_index = strfind(nom_image, '_');
        if ~isempty(underscore_index)
            matiere = extractBefore(nom_image, underscore_index(1));
        else
            matiere = 'Inconnue';
        end

        % Conversion en niveaux de gris
        if size(img, 3) == 3
            img = rgb2gray(img);
        end
        img = im2double(img); % Normalisation

        % --- Texture (GLCM) ---
        glcm = graycomatrix(img, 'Offset', [0 1]);
        stats = graycoprops(glcm, {'Contrast', 'Correlation', 'Energy', 'Homogeneity'});

        % --- Histogramme ---
        hist_vals = imhist(img);
        hist_vals = hist_vals / sum(hist_vals);

        % --- Forme ---
        bw = imbinarize(img);
        stats_region = regionprops(bw, 'Area', 'Eccentricity', 'Solidity', 'Perimeter');
        if isempty(stats_region)
            forme = [0 0 0 0];
        else
            stats_region = stats_region(1);
            forme = [stats_region.Area, stats_region.Eccentricity, stats_region.Solidity, stats_region.Perimeter];
        end

        % Regroupement
        vecteur = [stats.Contrast, stats.Correlation, stats.Energy, stats.Homogeneity, hist_vals', forme];
        donnees = [donnees; vecteur];
        noms_images{end+1} = nom_image;
        matieres{end+1} = matiere;
    end

    % Noms des colonnes
    noms_colonnes = [ ...
        "Image", "Matiere", ...
        "Contrast", "Correlation", "Energy", "Homogeneity", ...
        arrayfun(@(x) sprintf("HistBin_%d", x), 1:256, 'UniformOutput', false), ...
        "Area", "Eccentricity", "Solidity", "Perimeter" ...
    ];

    % Création du tableau final
    T = array2table([noms_images', matieres', num2cell(donnees)], 'VariableNames', noms_colonnes);

    % Sauvegarde CSV
    writetable(T, fichier_csv);

    disp(['Extraction terminée. Données enregistrées dans : ' fichier_csv]);
end