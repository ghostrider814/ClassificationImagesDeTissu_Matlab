%C:\Users\shint\OneDrive\Documents\MATLAB\ClassificationDimageDeTissus\Outils Pour Le Code\Image de tissus
%C:\Users\shint\OneDrive\Documents\MATLAB\ClassificationDimageDeTissus\Outils Pour Le Code\Images Redimensionnées
%C:\Users\shint\OneDrive\Documents\MATLAB\ClassificationDimageDeTissus\Outils Pour Le Code\Images Filtrées
%C:\Users\shint\OneDrive\Documents\MATLAB\ClassificationDimageDeTissus\Outils Pour Le Code\Images en niveau de gris
%C:\Users\shint\OneDrive\Documents\MATLAB\ClassificationDimageDeTissus\Outils Pour Le Code\Images normalisées
afficherImagesDossier("C:\Users\shint\OneDrive\Documents\MATLAB\ClassificationDimageDeTissus\Outils Pour Le Code\Image de tissus");
redimentionnement("C:\Users\shint\OneDrive\Documents\MATLAB\ClassificationDimageDeTissus\Outils Pour Le Code\Image de tissus","C:\Users\shint\OneDrive\Documents\MATLAB\ClassificationDimageDeTissus\Outils Pour Le Code\Images Redimensionnées",500,500);
afficherImagesDossier("C:\Users\shint\OneDrive\Documents\MATLAB\ClassificationDimageDeTissus\Outils Pour Le Code\Images Redimensionnées");

reductiondebruit("C:\Users\shint\OneDrive\Documents\MATLAB\ClassificationDimageDeTissus\Outils Pour Le Code\Images Redimensionnées","C:\Users\shint\OneDrive\Documents\MATLAB\ClassificationDimageDeTissus\Outils Pour Le Code\Images Filtrées","median");
afficherImagesDossier("C:\Users\shint\OneDrive\Documents\MATLAB\ClassificationDimageDeTissus\Outils Pour Le Code\Images Filtrées");

convertirEnNiveauDeGris("C:\Users\shint\OneDrive\Documents\MATLAB\ClassificationDimageDeTissus\Outils Pour Le Code\Images Filtrées","C:\Users\shint\OneDrive\Documents\MATLAB\ClassificationDimageDeTissus\Outils Pour Le Code\Images en niveau de gris")
afficherImagesDossier("C:\Users\shint\OneDrive\Documents\MATLAB\ClassificationDimageDeTissus\Outils Pour Le Code\Images en niveau de gris");

normalisation("C:\Users\shint\OneDrive\Documents\MATLAB\ClassificationDimageDeTissus\Outils Pour Le Code\Images en niveau de gris","C:\Users\shint\OneDrive\Documents\MATLAB\ClassificationDimageDeTissus\Outils Pour Le Code\Images normalisées");
afficherImagesDossier("C:\Users\shint\OneDrive\Documents\MATLAB\ClassificationDimageDeTissus\Outils Pour Le Code\Images normalisées");

extractionDeLacaracteristique("C:\Users\shint\OneDrive\Documents\MATLAB\ClassificationDimageDeTissus\Outils Pour Le Code\Images normalisées","C:\Users\shint\OneDrive\Documents\MATLAB\ClassificationDimageDeTissus\Outils Pour Le Code\caracteristiqueDimage.CSV");

%Affichages des caracteristique
afficher_tableau("C:\Users\shint\OneDrive\Documents\MATLAB\ClassificationDimageDeTissus\Outils Pour Le Code\caracteristiqueDimage.CSV");
entrainer_classifieur("C:\Users\shint\OneDrive\Documents\MATLAB\ClassificationDimageDeTissus\Outils Pour Le Code\caracteristiqueDimage.CSV");