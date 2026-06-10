function entropy = vnentropy(A)
    if (size(A,1) == 1) entropy = 0; %gestione del caso base
    else
    L = combinatorial_laplacian(A);
    h = @(x) -x.*log2(x);
    entropy = xtrace_fM(L, h, 20);
    end
end