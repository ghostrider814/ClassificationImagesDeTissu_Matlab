function afficherImagesDossier(dossier, extension)
% afficheImagesEtAttend Affiche toutes les images d'un dossier, attend un appui sur une touche,
% puis ferme la figure.
%
% Usage :
%   afficheImagesEtAttend('chemin/vers/dossier');
%   afficheImagesEtAttend('chemin/vers/dossier', '*.png');

    if nargin < 2
        extension = '*.jpg'; % Valeur par défaut
    end

    fichiers = dir(fullfile(dossier, extension));
    n = length(fichiers);

    if n == 0
        disp('Aucune image trouvée.');
        return;
    end

    rows = ceil(sqrt(n));
    cols = ceil(n / rows);

    fig = figure; % Sauvegarde du handle pour pouvoir fermer après

    for i = 1:n
        img = imread(fullfile(dossier, fichiers(i).name));
        subplot(rows, cols, i);
        imshow(img);
        title(fichiers(i).name, 'Interpreter', 'none');
    end

      % Ajout du titre principal avec le nom du dossier
    [~, nomDossier] = fileparts(dossier); % Récupère juste le nom du dossier
    sgtitle(['', nomDossier]);

    disp('Appuie sur une touche pour continuer...');
    pause;

    close(fig);
    disp('Affichage supprimé. Programme continué.');
end
