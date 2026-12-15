%% Procesa todas las muestras: carga, integra y exporta tabla
clear; clc

load('ejet.mat')          % t en minutos
load('muestras.mat')      % vectores columna

% descubre automáticamente variables vector (cualquier longitud)
vars = who;
nombres = {};
longitudes = [];
for k = 1:numel(vars)
    v = eval(vars{k});
    if isvector(v) && ~strcmp(vars{k}, 'ejet') && ~strcmp(vars{k}, 'ejenm')
        nombres{end+1} = vars{k};
        longitudes(end+1) = numel(v);
    end
end
nombres = sort(nombres);

% longitud más común entre los vectores detectados
N = mode(longitudes);
fprintf('Longitud de vectores detectada: %d puntos\n', N);

% busca el índice en ejet para tR ≈ 6.85 min
tR_objetivo = 6.85;
[~, idx_centro] = min(abs(ejet - tR_objetivo));
semi_ventana = 60;

fprintf('tR ≈ %.2f min → idx_centro = %d  |  semi_ventana = %d\n', ...
        ejet(idx_centro), idx_centro, semi_ventana);

T = table('Size', [numel(nombres), 4], ...
          'VariableTypes', {'string','double','double','double'}, ...
          'VariableNames', {'Muestra','Area','tR_min','idx_pico'});

mkdir('figuras_picos')

for k = 1:numel(nombres)
    signal = eval(nombres{k});

    [area, t_peak] = integra_pico(signal, ejet, idx_centro, semi_ventana, true);

    T.Muestra(k)    = nombres{k};
    T.Area(k)       = area;
    T.tR_min(k)     = t_peak;
    T.idx_pico(k)   = idx_centro;

    fprintf('%s → área = %.4f  (t_R = %.3f min)\n', nombres{k}, area, t_peak);

    saveas(gcf, fullfile('figuras_picos', [nombres{k} '.png']))
    close(gcf)
end

disp(T)
writetable(T, 'areas_integradas.xlsx')
fprintf('\nTabla exportada a areas_integradas.xlsx\n')
