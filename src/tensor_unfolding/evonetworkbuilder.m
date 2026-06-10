function matrici_mst = evonetworkbuilder(stocks)

% === Parametri iniziali ===
asset = fieldnames(stocks);        
num_asset = length(asset);

% === Deduzione campioni per giornata ===
esempio = stocks.(asset{1});

if isfield(esempio, 'Date')
    prima_data = esempio.Date{1};
    campioni_per_giornata = sum(strcmp(esempio.Date, prima_data));
else
    error('Campo "Date" non presente nella struct');
end

% === Estrazione prezzi di chiusura ===
max_len = 0;
for i = 1:num_asset
    max_len = max(max_len, length(stocks.(asset{i}).Close));
end

prezzi = NaN(max_len, num_asset);

for i = 1:num_asset
    chiusure = stocks.(asset{i}).Close;
    prezzi(1:length(chiusure), i) = chiusure(:);
end

% === Divisione in giornate ===
num_campioni = size(prezzi, 1);
num_giornate = floor(num_campioni / campioni_per_giornata);

% === Output: matrici ===
matrici_distanza = cell(num_giornate, 1);
matrici_mst = cell(num_giornate, 1);

for g = 1:num_giornate
    idx_start = (g-1)*campioni_per_giornata + 1;
    idx_end = g*campioni_per_giornata;
    
    blocco = prezzi(idx_start:idx_end, :);
    R = corrcoef(blocco, 'Rows', 'pairwise');
    D = sqrt(2 * (1 - R));
    
    for i = 1:num_asset
        D(i,i) = 5;
    end

    D(isnan(D)) = Inf; %evita errori nel MST
    matrici_distanza{g} = D;
    
    % === Costruzione MST ===
    Ggraph = graph(D, 'upper');
    T = minspantree(Ggraph,'Method','dense');
    
    A = full(adjacency(T) > 0);
    matrici_mst{g} = A;
end
end