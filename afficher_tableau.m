function afficher_tableau(fichier_csv)
    % Lire le tableau depuis le CSV
    T = readtable(fichier_csv);

    % Conversion : s'assurer que toutes les colonnes sont du bon type
    data = table2cell(T);  % Convertir tout le tableau en cellule
    columnNames = T.Properties.VariableNames;

    % Créer la figure et l’interface tableau
    figure('Name', 'Tableau des Caractéristiques', 'NumberTitle', 'off', ...
           'Units', 'normalized', 'Position', [0.1 0.1 0.8 0.8]);

    uitable('Data', data, ...
            'ColumnName', columnNames, ...
            'Units', 'normalized', ...
            'Position', [0 0 1 1]);
end