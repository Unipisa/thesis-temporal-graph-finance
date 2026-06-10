function plotcentrCAP(A, opts)
% plotcentr con 3 approcci per “domare” le punte in surf:
%   opts.method = 'cap' | 'asinh' | 'zlim_arrows'
%   Opzioni utili:
%     - per 'cap' e 'zlim_arrows': opts.q (default 0.995), opts.alpha_cut (default 0.35)
%     - per 'asinh': nessun parametro obbligatorio (scala stimata dai dati)

    if nargin < 2 || isempty(opts), opts = struct; end
    if ~isfield(opts,'method'), opts.method = 'cap'; end

    % === Preprocessing invariato ===
    A = 100*A; % importanza percentuale
    [m,n] = size(A);
    v = A(m,:);
    A = A(1:(m-1),1:n);
    [X, Y] = meshgrid(1:size(A,2), 1:size(A,1));
    Zorig = A;

    % Parametri di default
    if ~isfield(opts,'q'), opts.q = 0.995; end
    if ~isfield(opts,'alpha_cut'), opts.alpha_cut = 0.35; end

    % =====================================================================
    % FIGURA 1: SURF (DOVE SI APPLICA L’APPROCCIO)
    % =====================================================================
    figure(1);

    switch lower(opts.method)
        case 'cap'
            % ---- APPROCCIO 1: CAP + EVIDENZIAZIONE ----
            cap = quantile(Zorig(:), opts.q);
            Zplot = min(Zorig, cap);     % geometria cappata
            Cplot = Zorig;               % colori sui valori reali
            mask  = Zorig > cap;         % dove è stato tagliato

            h = surf(X, Y, Zplot, Cplot, 'EdgeColor','none'); % <== QUI si usa Zplot
            shading interp
            colormap turbo
            colorbar
            % Colori mappati su [min, cap] così i >cap saturano
            clim([min(Zorig(:)) cap]);
            % La vista Z combacia col capping
            zlim([min(Zplot(:)) cap]);
            set(gca,'Clipping','on');

            % Trasparenza nelle celle cappate
            Aalpha = ones(size(Zplot));
            Aalpha(mask) = opts.alpha_cut; % evidenziazione
            set(h,'AlphaData',Aalpha,'FaceAlpha','interp');

            % (Opzionale) contorno sulla frontiera cappata
            hold on
            contour3(X, Y, double(mask), [1 1], 'k', 'LineWidth', 1.0);
            hold off

        case 'asinh'
            % ---- APPROCCIO 2: COMPRESSIONE ASINH DELLA GEOMETRIA ----
            u = [1, 29, 68, 75];
            B = zeros(m-1,n);
            for i = u
                B(m-1, i)=Zorig(m-1, i);
                Zorig(m-1,i)=0;
            end
            s = iqr(Zorig(:));
            if s==0, s = std(Zorig(:)); end
            if s==0, s = 1; end

            Zplot = asinh(B ./ s);
            surf(X, Y, Zplot, zeros(size(Zplot)), 'EdgeColor','none'); % tutti 0 -> estremo basso
            colormap turbo
            colorbar

            hold on

            Zplot = asinh(Zorig ./ s);   % geometria compressa
            Cplot = Zorig;               % colori sui valori reali
            surf(X, Y, Zplot, Cplot, 'EdgeColor','none');  % <== QUI si usa Zplot
            shading interp
            %colormap(flip(parula,1))
            colormap turbo
            colorbar
            % Mappa colori sull’intero range reale
            clim([min(Zorig(:)) max(Zorig(:))]);

            % Ticks Z con etichette riportate alla scala reale
            zt = get(gca,'ZTick');
            ztlbl = arrayfun(@(t) sprintf('%.2g', s*sinh(t)), zt, 'UniformOutput', false);
            set(gca,'ZTickLabel', ztlbl)
            ylabel(colorbar,'Z (reale)')
            

        case 'zlim_arrows'
            % ---- APPROCCIO 3: SOLO ZLIM + FRECCE INDICATRICI ----
            cap = quantile(Zorig(:), opts.q);
            Zplot = Zorig;               % geometria originale
            Cplot = Zorig;

            surf(X, Y, Zplot, Cplot, 'EdgeColor','none');  % <== QUI si usa Zplot (originale)
            shading interp
            colormap turbo
            colorbar

            % Taglio la vista su Z, senza alterare i dati
            zl = [min(Zorig(:)) cap];
            zlim(zl);
            set(gca,'Clipping','on');

            % Frecce verticali nei punti oltre cap
            hold on
            mask = Zorig > cap;
            [ii,jj] = find(mask);
            if ~isempty(ii)
                x0 = X(sub2ind(size(Zorig), ii, jj));
                y0 = Y(sub2ind(size(Zorig), ii, jj));
                z0 = cap*ones(size(ii));
                % frecce lunghe ~10% del range visibile
                dz = 0.1 * (zl(2) - zl(1)) * ones(size(ii));
                quiver3(x0, y0, z0, 0*dz, 0*dz, dz, 0, 'k'); % scale=0 => lunghezze assolute
            end
            hold off

        otherwise
            error('opts.method deve essere ''cap'', ''asinh'' o ''zlim_arrows''.');
    end

    % Etichette (invariate)
    h = xlabel({'Indice della','criptovaluta'},'HorizontalAlignment','center');
    pos = get(h, 'Position'); set(h, 'Position', pos + [0 0.2 0]);
    h = ylabel({'Indice della','giornata'},'HorizontalAlignment','center');
    pos = get(h, 'Position'); set(h, 'Position', pos + [150 -0.2 3.5]);
    zlabel('Importanza percentuale');
    view(45, 30)

    % =====================================================================
    % FIGURA 2: BAR (INVARIATA, salvo uniformare il blu richiesto)
    % =====================================================================
    figure(2);
    h = bar(v);
    xlabel('Indice della criptovaluta');
    ylabel('Importanza media percentuale');
    % Colore blu #003C71
    h.FaceColor = [0, 60/255, 113/255];
end
