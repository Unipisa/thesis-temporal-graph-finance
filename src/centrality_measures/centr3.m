function C = centr3(A, M, n)
% A = matrice ottenuta dal grafo temporale a seguito di tensor unfolding
% M = numero di grafi nel network temporale
% n = taglia dei grafi nel network temporale
vn = vnentropy(A);
C = zeros(M+1, n); ui = zeros(1,n);
for i = 1:M
    parfor j = 1:n %per calcolo ottimizzato
        idx = 1:M*n;
        idx = setdiff(idx, j+(i-1)*n);
        Aij = A(idx, idx);
        nvn = vnentropy(Aij);
        ui(j) = abs(vn - nvn);
        fprintf('\rCompletato: %d%% al tempo %d\n', j, i);
    end
    ui = ui/norm(ui,1); 
    C(i,:) = ui;
    fprintf('Completato calcolo al tempo %d\n', i);
end

u = zeros(1,n);
for j = 1:n
    idx = 1:M*n;
    for i = 1:M
        idx = setdiff(idx,j+(i-1)*n);
    end
    Aj = A(idx, idx);
    u(j) = abs(vn - vnentropy(Aj));
end
u = u/norm(u,1); 
C(M+1,:) = u;
end
