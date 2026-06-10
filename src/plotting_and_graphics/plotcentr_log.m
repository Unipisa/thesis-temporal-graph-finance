function plotcentr_log(A)
A = 100*A; % importanza percentuale
[m,n] = size(A);
v = A(m,:);
A = A(1:(m-1),1:n);

% --- Geometria + Colormap in scala logaritmica ---
Zorig = abs(A);                                   % colori/valori reali (non negativi)
s = 0.3*std(Zorig(:), 'omitnan'); if isnan(s) || s==0, s = 1; end
Zplot = log1p(Zorig ./ s);                        % scala log per geometria e colori

[X, Y] = meshgrid(1:size(A,2), 1:size(A,1));

figure(1);
% Colori anch'essi sulla scala log (coerenti con Zplot)
surf(X, Y, Zplot, Zplot, 'EdgeColor','none');
shading interp
colormap turbo
colorbar
clim([min(Zplot(:),[],'omitnan') max(Zplot(:),[],'omitnan')]);  % limiti colormap sulla scala log

% Etichette Z riportate alla scala reale (max 1 decimale)
ax = gca;
zt = get(ax,'ZTick');
z_real = s*(exp(zt) - 1);
set(ax,'ZTickLabel', arrayfun(@(t) num2str(round(t,1)), z_real, 'UniformOutput', false));

h = xlabel({'Indice della','criptovaluta'},'HorizontalAlignment','center');
pos = get(h, 'Position'); set(h, 'Position', pos + [0 0.2 0]);

h = ylabel({'Indice della','giornata'},'HorizontalAlignment','center');
pos = get(h, 'Position'); set(h, 'Position', pos + [150 -0.2 1.3]);

zlabel('Importanza percentuale');
view(45, 30)

figure(2);
h = bar(v);
xlabel('Indice della criptovaluta');
ylabel('Importanza media percentuale');
% Colore blu #003C71
h.FaceColor = [0, 60/255, 113/255];
end
