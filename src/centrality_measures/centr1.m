function C = centr1(A, M, n, tol, maxIter)
% A = matrice ottenuta dal grafo temporale a seguito di tensor unfolding
% M = numero di grafi nel network temporale
% n = taglia dei grafi nel network temporale

if nargin < 4, tol = 1e-10; end
if nargin < 5, maxIter = 1e10; end

k = M*n;
w = rand(k,1);
w = w / norm(w,1);

for k = 1:maxIter
    y = A * w;
    x = y / norm(y,1);
    if norm(x - w,1) < tol
        w = x;
        break
    end
    w = x;
end

C = zeros(M+1, n);
y = zeros(M,1);
for i = 1:M
    for j = 1:n
        y(i) = y(i) + w(j+(i-1)*n);
    end
    y(i) = sum(w(1+(i-1)*n: i*n));
end

for i = 1:M
    for j = 1:n
        C(i,j) = w(j+(i-1)*n)/y(i);
    end
end

v = ones(1,M)*C(1:M,1:n);
C(M+1,1:n) = v/norm(v,1);
end

