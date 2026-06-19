function model = entrainer_classifieur(fichier_csv)
    % Lire les données depuis le fichier CSV
    T = readtable(fichier_csv);
    X = T{:, 3:end};              % Caractéristiques
    Y = categorical(T{:, 2});     % Étiquettes (matière)

    % Paramètre de validation croisée
    k = 5;
    rng(1); % Pour reproductibilité
    cv = cvpartition(Y, 'KFold', k);

    f1_scores = zeros(k, 1);
    aucs = zeros(k, 1);
    accuracies = zeros(k, 1);

    for i = 1:k
        trainIdx = training(cv, i);
        testIdx = test(cv, i);
        Xtrain = X(trainIdx, :);
        Ytrain = Y(trainIdx);
        Xtest = X(testIdx, :);
        Ytest = Y(testIdx);

        % Entraîner un SVM multiclasses (ECOC)
        model = fitcecoc(Xtrain, Ytrain);

        % Prédictions
        Ypred = predict(model, Xtest);

        % Accuracy
        acc = sum(Ypred == Ytest) / numel(Ytest);
        accuracies(i) = acc;

        % F1-score macro
        f1_scores(i) = f1score_macro(Ytest, Ypred);

        % AUC-ROC (si binaire)
        try
            [~, score] = predict(model, Xtest);
            if size(score, 2) == 2
                [~,~,~,AUC] = perfcurve(Ytest, score(:,2), model.ClassNames{2});
                aucs(i) = AUC;
            else
                aucs(i) = NaN;
            end
        catch
            aucs(i) = NaN;
        end
    end

    % === Affichage console ===
    fprintf('Validation croisée %d-fold terminée.\n', k);
    fprintf('Accuracy moyenne : %.2f %%\n', mean(accuracies) * 100);
    fprintf('F1-score moyen : %.2f\n', mean(f1_scores));
    if all(~isnan(aucs))
        fprintf('AUC-ROC moyen : %.2f\n', mean(aucs));
    else
        fprintf('AUC-ROC non calculable pour données multiclasses.\n');
    end

    % === Réentraîner sur toutes les données ===
    model = fitcecoc(X, Y);

    % === Matrice de confusion avec pourcentages ===
    Ypred_all = predict(model, X);
    figure;
    cm = confusionchart(Y, Ypred_all, 'Normalization', 'row-normalized');
    title('Matrice de confusion avec pourcentages');
    cm.FontSize = 12;

    % === Figure des scores ===
    figure;
    mean_auc = mean(aucs(~isnan(aucs)));
    scores = [mean(accuracies)*100, mean(f1_scores)*100, mean_auc*100];
    bar(scores);
    set(gca, 'XTickLabel', {'Accuracy', 'F1-score', 'AUC-ROC'});
    ylabel('Score (%)');
    ylim([0 100]);
    title('Scores de performance du modèle');
    grid on;

    % === Sauvegarde du modèle final ===
    save('modele_matiere.mat', 'model');
end

function score = f1score_macro(y_true, y_pred)
    % Calcul du F1-score macro pour un problème multiclasses
    classes = categories(y_true);
    f1 = zeros(length(classes),1);
    for i = 1:length(classes)
        c = classes{i};
        tp = sum((y_pred == c) & (y_true == c));
        fp = sum((y_pred == c) & (y_true ~= c));
        fn = sum((y_pred ~= c) & (y_true == c));
        if tp + fp == 0 || tp + fn == 0
            f1(i) = 0;
        else
            precision = tp / (tp + fp);
            recall = tp / (tp + fn);
            if precision + recall == 0
                f1(i) = 0;
            else
                f1(i) = 2 * (precision * recall) / (precision + recall);
            end
        end
    end
    score = mean(f1);
end
