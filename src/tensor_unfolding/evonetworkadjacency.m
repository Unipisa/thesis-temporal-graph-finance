function big_matrix = evonetworkadjacency(stocks)

matrici_mst=evonetworkbuilder(stocks);
G = length(matrici_mst);
n = size(matrici_mst{1}, 1);
N = G * n;
big_matrix = sparse(N, N);

% === Costruzione matrice a blocchi ===
for g = 1:G
    idx = (g-1)*n + (1:n);
    big_matrix(idx, idx) = sparse(matrici_mst{g});
    if g < G
        idx_next = g*n + (1:n);
        big_matrix(idx, idx_next) = speye(n);
    end
end
end
