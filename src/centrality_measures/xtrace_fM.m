 function [t,err] = xtrace_fM(A, h, m)
 N = size(A,1); m = floor(m/2);
 % Helper functions
 cnormc = @(M) M ./ vecnorm(M,2,1);
 diag_prod = @(A,B) sum(conj(A).*B,1).'; % computes diag(A’*B)
 % Randomized SVD
 Om = sqrt(N)*cnormc(randn(N, m));
 %Y = A*Om;
 Y = zeros(size(A, 1, size(Om, 2)));
 for j = 1 : size(Om, 2)
     Y(:,j) = lanczos_fAb(A, Om(:,j), h);
 end

 [Q,R] = qr(Y,0);
 % Normalization
 W = Q'*Om;
 S = cnormc(inv(R)');
 scale = (N- m + 1) ./ (N- (vecnorm(W)').^2 ...
 + abs(diag_prod(S,W) .* vecnorm(S)').^2);
 % Quantities needed for trace estimation
 %Z = A*Q;
 Z = zeros(size(A, 1), size(Q, 2));
 for j = 1 : size(Q, 2)
     Z(:,j) =  lanczos_fAb(A, Q(:,j), h);
 end
 
 H = Q'*Z; HW = H*W; T=Z'*Om;
 dSW = diag_prod(S, W); dSHS = diag_prod(S, H*S);
 dTW = diag_prod(T, W); dWHW = diag_prod(W, HW);
 dSRmHW = diag_prod(S, R-HW); dTmHRS = diag_prod(T-H'*W,S);
 % Trace estimate
 ests = trace(H)*ones(m,1)- dSHS + (dWHW- dTW + dTmHRS .* dSW...
 + abs(dSW).^2 .* dSHS + conj(dSW) .* dSRmHW) .* scale;
 t = mean(ests);
 err = std(ests)/sqrt(m);
 end