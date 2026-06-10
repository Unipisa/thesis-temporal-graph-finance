function plotcentr(A)
A = 100*A; %importanza percentuale
[m,n] = size(A);
v = A(m,:);
A = A(1:(m-1),1:n);
[X, Y] = meshgrid(1:size(A,2), 1:size(A,1));
figure(1);

surf(X, Y, A);
shading interp
colormap turbo
colorbar
h = xlabel({'Indice della','criptovaluta'},'HorizontalAlignment','center');
pos = get(h, 'Position');
set(h, 'Position', pos + [0 0.2 0]);
h = ylabel({'Indice della','giornata'},'HorizontalAlignment','center');
pos = get(h, 'Position');
set(h, 'Position', pos + [150 -0.2 3.5]);
zlabel('Importanza percentuale');

% Componi il titolo
%titolo = sprintf('Grafico della %s su %s', descr_i, dataset_type);
%title(titolo, 'Interpreter', 'latex');
view(45, 30)

figure(2);

h = bar(v);
xlabel('Indice della criptovaluta');
ylabel('Importanza media percentuale');
%title(titolo, 'Interpreter', 'latex');
% Colore blu #003C71
h.FaceColor = [0, 60/255, 113/255];
end