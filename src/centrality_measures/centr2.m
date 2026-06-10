function C = centr2(A, M, n, d)
% A = matrice ottenuta dal grafo temporale a seguito di tensor unfolding
% M = numero di grafi nel network temporale
% n = taglia dei grafi nel network temporale
%nel caso di campione di tempi equispaziati (suppongo beta = 1)
if nargin < 4
    d = ones(M,1)*(1-exp(-1));
    d(1) = 1;
end

A = A - sparse(diag(diag(A,n), n)); %elimino blocchi identità
alfa = 1/norm(A,inf); %sovrastimo il massimo dei raggi spettrali
for i = 1:M
    ind = (i-1)*n + (1:n);
    A(ind, ind) = alfa*A(ind, ind); %scalo i blocchi
end
betal = 1 - d(2:M); %ricostruzione della diagonale scalata
betal = repelem(betal, n); %kron(betal, ones(n,1));
A = A + sparse(diag(betal, n));

C = zeros(M+1,n);
for i = 1:M
    e = zeros(M,1);
    e(i) = 1;
    b = kron(e,ones(n,1));
    v = gmres((speye(M*n)-A), b, 100, 1e-6, 100);
    Si1 = (kron(d,speye(n))')*v - ones(n,1);
    C(i,1:n) = Si1 / norm(Si1, 1);
end

v = ones(1,M)*C(1:M,1:n);
C(M+1,1:n) = v/norm(v,1);

end