function latex = table2latex_snippet(T, varargin)
%TABLE2LATEX_SNIPPET  Converte una table MATLAB in uno snippet LaTeX (tabular)
%   latex = table2latex_snippet(T)               % default
%   latex = table2latex_snippet(T,'Precision',3,'Booktabs',true,'RowNames',true)
%
% Opzioni (Name-Value):
%   'Precision'  : cifre decimali per i numeri (default 3)
%   'Booktabs'   : usa \toprule \midrule \bottomrule (default true)
%   'RowNames'   : include RowNames se presenti (default true)
%   'NaNString'  : stringa per NaN/missing (default '\texttt{NaN}')
%   'Align'      : 'auto' (default) oppure char array tipo 'lcr' per le colonne

% --- parse
p = inputParser;
p.addParameter('Precision', 3);
p.addParameter('Booktabs', true);
p.addParameter('RowNames', true);
p.addParameter('NaNString', '\texttt{NaN}');
p.addParameter('Align', 'auto'); % oppure tipo 'lcrr'
p.parse(varargin{:});
opt = p.Results;

% --- preparazione
if ~istable(T), error('Input must be a table.'); end
n = width(T);
hasRowNames = ~isempty(T.Properties.RowNames) && opt.RowNames;

% tipo colonne e allineamento
colAlign = repmat('l',1,n); % default
for j = 1:n
    v = T{:,j};
    if isnumeric(v) || islogical(v) || isduration(v) || isdatetime(v)
        colAlign(j) = 'r';
    else
        colAlign(j) = 'l';
    end
end
if hasRowNames
    colAlign = ['l' colAlign];
end
if ~strcmp(opt.Align,'auto')
    % usa specifica utente (verifica lunghezza)
    if length(opt.Align) ~= length(colAlign)
        error('Align length must match number of columns (%d).', length(colAlign));
    end
    colAlign = opt.Align;
end

% intestazione
varNames = T.Properties.VariableNames;
varNames = cellfun(@(s) escapeLatex(prettyVarName(s)), varNames, 'uni', 0);

% righe
data = cell(height(T), n);
for j = 1:n
    v = T{:,j};
    data(:,j) = colToCell(v, opt);
end
if hasRowNames
    rowNames = T.Properties.RowNames;
    rowNames = cellfun(@escapeLatex, rowNames, 'uni', 0);
    data = [rowNames(:) data];
end

% header completo
if hasRowNames
    header = [' & ' strjoin(varNames, ' & ')];
else
    header = strjoin(varNames, ' & ');
end
header = [header ' \\']; % due backslash per fine riga LaTeX

% costruzione LaTeX
lines = {};
lines{end+1} = sprintf('\begin{tabular}{%s}', colAlign);
if opt.Booktabs
    %lines{end+1} = '\toprule';
else
    lines{end+1} = '\hline';
end

lines{end+1} = header;

if opt.Booktabs
    lines{end+1} = '\midrule';
else
    lines{end+1} = '\hline';
end

for i = 1:size(data,1)
    rowi = strjoin(data(i,:), ' & ');
    lines{end+1} = [rowi ' \\']; % fine riga tabella
end

if opt.Booktabs
    %lines{end+1} = '\bottomrule';
else
    lines{end+1} = '\hline';
end
lines{end+1} = '\end{tabular}';

latex = strjoin(lines, newline);
end

% ---------- helper: formatta una colonna in cell array di stringhe
function c = colToCell(v, opt)
m = numel(v);
c = cell(m,1);
if isnumeric(v) || islogical(v)
    for k = 1:m
        x = v(k);
        if ismissingVal(x)
            c{k} = opt.NaNString;
        elseif islogical(x)
            c{k} = escapeLatex(char(string(x)));
        elseif isnumeric(v) || islogical(v)
        for k = 1:m
            x = v(k);
            if ismissingVal(x)
                c{k} = opt.NaNString;
            elseif islogical(x)
                c{k} = escapeLatex(char(string(x)));
            elseif mod(x,1)==0   % <--- se è intero
                c{k} = sprintf('%d', x);
            else
                fmt = sprintf('%%.%df', opt.Precision);
                c{k} = sprintf(fmt, x);
            end
        end
        end
    end
elseif isstring(v) || iscellstr(v)
    for k = 1:m
        s = v(k);
        if ismissing(s)
            c{k} = opt.NaNString;
        else
            c{k} = escapeLatex(char(s));
        end
    end
elseif isdatetime(v)
    for k = 1:m
        if ismissing(v(k)), c{k} = opt.NaNString; else
            c{k} = escapeLatex(char(string(v(k))));
        end
    end
elseif isduration(v)
    for k = 1:m
        if ismissing(v(k)), c{k} = opt.NaNString; else
            c{k} = escapeLatex(char(string(v(k))));
        end
    end
else
    % fallback: to string
    for k = 1:m
        if ismissing(v(k)), c{k} = opt.NaNString; else
            c{k} = escapeLatex(char(string(v(k))));
        end
    end
end
end

% ---------- helper: missing numerico
function tf = ismissingVal(x)
tf = (isnumeric(x) && (isnan(x) || isinf(x))) || (islogical(x) && ismissing(x));
end

% ---------- helper: escape caratteri LaTeX
function out = escapeLatex(s)
if ~ischar(s), s = char(string(s)); end
% Ordine importante: prima il backslash
repl = { ...
    '\', '\textbackslash{}'; ...
    '%', '\%'; ...
    '_', '\_'; ...
    '&', '\&'; ...
    '#', '\#'; ...
    '$', '\$'; ...
    '{', '\{'; ...
    '}', '\}'; ...
    '~', '\textasciitilde{}'; ...
    '^', '\textasciicircum{}' ...
    };
out = s;
for i = 1:size(repl,1)
    out = strrep(out, repl{i,1}, repl{i,2});
end
end

% ---------- helper: abbellisce i nomi variabili MATLAB in header
function s = prettyVarName(s)
% rimpiazza underscore con spazi per leggibilità; evita \emph o underline
s = strrep(s, '_', ' ');
end
