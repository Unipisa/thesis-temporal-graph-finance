function L = combinatorial_laplacian(A)
    n = size(A,1);
    d = A*ones(n,1); %è un vettore colonna
    d(d==0) = 1; %gestione dei dangling nodes
    d = d.^(-1); %devo moltiplicare per i gradi inversi
    
    P =  spdiags(d, 0, n, n) * A;
       
    %calcolo alternativo di w con metodo delle potenze
    % if nargin < 2, maxIter = 1e6; end
    % w = rand(n,1);
    % w = w / norm(w,1);
    % for k = 1:maxIter
    %     y = P' * w;
    %     x = y / norm(y,1);
    %     if norm(x - w,1) < 1e-6
    %         w = x;
    %         break
    %     end
    %     w = x;
    % end

    [vv, dd] = eigs(P', 5, 'lm');
    [~, idx] = min(abs(diag(dd) - 1));
    w = vv(:, idx); w = w / sum(w);
    Phi = spdiags(w, 0, n, n);
    L = Phi - (Phi*P+ P'*Phi)/2;
end