function y = lanczos_fAb(A, b, fhandle, ell)
    n = size(A,1);
    if nargin < 4, ell = min(n-1, 50); end
    
    if ~isvector(b) || length(b) ~= n
        error('b deve essere un vettore di lunghezza n.');
    end
    if ell < 1
        error('ell deve essere >= 1.');
    end
    ell = min(ell, n);

    b = b(:);
    beta0 = norm(b);
    if beta0 == 0
        y = zeros(n,1, 'like', A);
        return;
    end

    if ~isequal(A, A')
        A = (A + A')/2;
    end

    V     = zeros(n, ell);
    alpha = zeros(ell, 1);
    bet   = zeros(ell+1, 1);

    Anorm = norm(A, 'fro');
    if Anorm == 0
        FT = fhandle(zeros(1, 'like', A));
        y  = FT * b;
        return;
    end
    tol_break = max(eps(class(Anorm)) * Anorm, realmin(class(Anorm)));

    v_prev = zeros(n,1, 'like', A);
    v      = b / beta0;
    V(:,1) = v;

    m = ell;
    for j = 1:ell
        w        = A*v - bet(j)*v_prev;
        alpha(j) = v' * w;
        w        = w - alpha(j)*v;
        bet(j+1) = norm(w);
        if bet(j+1) <= tol_break
            m = j;
            break;
        end
        v_prev = v;
        v = w / bet(j+1);
        if j < ell
            V(:,j+1) = v;
        end
    end

    V = V(:,1:m);
    d = alpha(1:m);
    s = bet(2:m);
    T = diag(d) + diag(s,1) + diag(s,-1);

    e1 = zeros(m,1); e1(1) = 1;
    [U,D] = eig(T); %T = U*D*U'
    d = diag(D);
    d(d <= 0) = eps;
    FD = diag(fhandle(d));
    FT = U*FD*U';
    y  = beta0 * (V * (FT * e1));
end
