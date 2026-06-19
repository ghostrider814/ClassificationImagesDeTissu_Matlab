function [trainedModel, validationMetrics] = trainetValidationTissueClassifier(featuresCSVPath, labelColumnName)
% Entraîne et valide un modèle de classification de tissus à partir d'un fichier CSV de caractéristiques.
%
% Input:
%   featuresCSVPath - Chemin vers le fichier CSV contenant les caractéristiques extraites.
%   labelColumnName - Nom de la colonne dans le CSV qui contient les étiquettes de classe.
%                     Par exemple: 'Label', 'Classe', etc.
%
% Output:
%   trainedModel    - Le modèle de machine learning entraîné.
%   validationMetrics - Structure contenant les métriques de performance de la validation croisée.

    disp('--- Étape 1: Chargement des Caractéristiques et des Étiquettes ---');
    fprintf('Chargement des données depuis: %s\n', featuresCSVPath);

    % Lire le fichier CSV. MATLAB lit les en-têtes automatiquement.
    data = readtable(featuresCSVPath);

    % Extraire les étiquettes de la colonne spécifiée
    if ~ismember(labelColumnName, data.Properties.VariableNames)
        error('La colonne des étiquettes "%s" n''a pas été trouvée dans le fichier CSV. Assurez-vous qu''elle existe et que le nom est correct.', labelColumnName);
    end
    labels = data.(labelColumnName);

    % Supprimer la colonne des noms d'images et la colonne des étiquettes pour obtenir uniquement les caractéristiques numériques
    % Assurez-vous que 'ImageName' et la colonne des étiquettes sont exclues.
    featureColumnNames = data.Properties.VariableNames;
    featureColumnNames = featureColumnNames(~ismember(featureColumnNames, {'ImageName', labelColumnName}));
    features = table2array(data(:, featureColumnNames));

    fprintf('Caractéristiques chargées. Dimensions: %dx%d\n', size(features, 1), size(features, 2));
    fprintf('Étiquettes chargées. Nombre: %d\n', length(labels));
    fprintf('Classes uniques détectées: %s\n', strjoin(unique(string(labels)), ', '));

    % Convertir les étiquettes en type catégorique pour la classification
    if ~iscategorical(labels)
        labels = categorical(labels);
    end

    % --- Étape 2: Sélection du Modèle de Machine Learning ---
    disp('--- Étape 2: Sélection du Modèle de Machine Learning ---');
    fprintf('Pour ce type de données de caractéristiques extraites, le *Machine à Vecteurs de Support (SVM)* ou le *K-plus proches voisins (K-NN)* sont des choix robustes et fréquemment utilisés.\n');
    fprintf('Nous allons utiliser le *SVM* avec un noyau RBF comme modèle par défaut pour cet exemple.\n');
    fprintf('Vous pouvez facilement remplacer "fitcsvm" par "fitcknn" pour K-NN si vous le souhaitez.\n');

    % --- Étape 3: Entraînement et Validation du Modèle ---
    disp('--- Étape 3: Entraînement et Validation du Modèle ---');
    fprintf('Utilisation de la validation croisée (k-fold) pour évaluer les performances du modèle.\n');

    k = 5; % Nombre de plis pour la validation croisée
    cv = cvpartition(labels, 'KFold', k); % Créer une partition de validation croisée

    % Initialiser les métriques pour stocker les résultats de chaque pli
    foldAccuracy = zeros(k, 1);
    foldF1Score = zeros(k, 1);

    fprintf('Début de la validation croisée (%d-fold)...\n', k);

    for i = 1:k
        fprintf('  Pli %d/%d:\n', i, k);
        trainIdx = cv.training(i);
        testIdx = cv.test(i);

        X_train = features(trainIdx, :);
        y_train = labels(trainIdx);
        X_test = features(testIdx, :);
        y_test = labels(testIdx);

        % Entraîner le modèle SVM sur le pli d'entraînement
        % 'Standardize', true est souvent bénéfique pour les SVM
        modelFold = fitcsvm(X_train, y_train, 'KernelFunction', 'rbf', 'Standardize', true);
        
        % Prédire sur le pli de test
        y_pred = predict(modelFold, X_test);

        % Évaluer les performances pour le pli actuel
        [C_fold, order_fold] = confusionmat(y_test, y_pred);
        
        accuracy_fold = sum(diag(C_fold)) / sum(C_fold(:));
        
        % Calculer le Score F1 (macro-moyenne pour la simplicité si plusieurs classes)
        numClasses = size(C_fold, 1);
        f1_sum = 0;
        for c_idx = 1:numClasses
            truePositives = C_fold(c_idx, c_idx);
            falsePositives = sum(C_fold(:, c_idx)) - truePositives;
            falseNegatives = sum(C_fold(c_idx, :)) - truePositives;
            
            precision_c = 0; recall_c = 0; f1_c = 0;
            if (truePositives + falsePositives) ~= 0
                precision_c = truePositives / (truePositives + falsePositives);
            end
            if (truePositives + falseNegatives) ~= 0
                recall_c = truePositives / (truePositives + falseNegatives);
            end
            if (precision_c + recall_c) ~= 0
                f1_c = 2 * (precision_c * recall_c) / (precision_c + recall_c);
            end
            f1_sum = f1_sum + f1_c;
        end
        f1Score_fold = f1_sum / numClasses;

        foldAccuracy(i) = accuracy_fold;
        foldF1Score(i) = f1Score_fold;
        
        fprintf('    Exactitude du Pli %d: %.4f\n', i, accuracy_fold);
        fprintf('    Score F1 du Pli %d: %.4f\n', i, f1Score_fold);
    end

    % Performances moyennes sur tous les plis
    meanAccuracy = mean(foldAccuracy);
    meanF1Score = mean(foldF1Score);

    fprintf('\nRésultats Moyens de la Validation Croisée:\n');
    fprintf('Exactitude moyenne: %.4f\n', meanAccuracy);
    fprintf('Score F1 moyen: %.4f\n', meanF1Score);

    % Stocker les métriques de validation
    validationMetrics.meanAccuracy = meanAccuracy;
    validationMetrics.meanF1Score = meanF1Score;
    validationMetrics.foldAccuracies = foldAccuracy;
    validationMetrics.foldF1Scores = foldF1Score;

    % Entraîner le modèle final sur l'ensemble complet des caractéristiques
    disp('Entraînement du modèle final sur l''ensemble complet des données...\n');
    trainedModel = fitcsvm(features, labels, 'KernelFunction', 'rbf', 'Standardize', true);
    fprintf('Modèle SVM final entraîné avec succès.\n');

    disp('Le modèle est maintenant entraîné et ses performances de validation ont été évaluées.');
    disp('La variable "trainedModel" contient le classifieur prêt à être utilisé pour la prédiction.');
end