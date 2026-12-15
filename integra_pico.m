function [area, t_peak, resultados] = integra_pico(signal, t, idx_centro, semi_ventana, plotear)
%INTEGRA_PICO  Integra un pico conocido en una posición fija.
%   [area, t_peak, resultados] = integra_pico(signal, t, idx_centro, semi_ventana, plotear)
%
%   Entrada:
%       signal       - vector columna 1500×1 (señal corregida o cruda)
%       t            - vector columna de tiempo (ej. ejet, 1500×1)
%       idx_centro   - índice aproximado del pico (ej. 1034)
%       semi_ventana - semi-ancho en puntos para buscar bordes (defecto: 50)
%       plotear      - true (defecto) grafica la figura; false la omite
%
%   Salida:
%       area         - área integrada (trapz)
%       t_peak       - tiempo de retención del pico (min)
%       resultados   - struct con campos: t_inicio, t_fin, idx_inicio,
%                      idx_fin, area_base, signal_recortada

% --- validación ---
arguments
    signal (:,1) double
    t (:,1) double
    idx_centro (1,1) double {mustBeInteger, mustBePositive} = 1034
    semi_ventana (1,1) double {mustBePositive} = 60
    plotear (1,1) logical = true
end
n = length(signal);

% límites de la ventana de búsqueda
i0 = max(1, idx_centro - semi_ventana);
i1 = min(n, idx_centro + semi_ventana);

% recorte
t_reg = t(i0:i1);
s_reg = signal(i0:i1);

% detección automática de bordes del pico:
%   buscar hacia izquierda y derecha desde el centro
%   hasta que la señal atraviese un umbral cerca del mínimo local
s_min = min(s_reg);
s_max = max(s_reg);
umbral = s_min + 0.02 * (s_max - s_min);  % 2% del rango

% centro relativo dentro de la ventana
c = idx_centro - i0 + 1;

% borde izquierdo
izq = c;
while izq > 1 && s_reg(izq) > umbral
    izq = izq - 1;
end

% borde derecho
der = c;
while der < length(s_reg) && s_reg(der) > umbral
    der = der + 1;
end

% si no se detectó pico, área = 0
if izq == der
    area = 0;
    t_peak = t(idx_centro);
    resultados = struct('t_inicio',NaN,'t_fin',NaN,'idx_inicio',NaN,...
        'idx_fin',NaN,'area_base',0,'s_recorte',[],'t_recorte',[]);
    if nargout == 0, fprintf('Área = 0 (pico no detectado)\n'); end
    return
end

% corrección de línea de base local (recta entre bordes)
m_base = (s_reg(der) - s_reg(izq)) / (t_reg(der) - t_reg(izq));
b_base = s_reg(izq) - m_base * t_reg(izq);
base_local = m_base * t_reg(izq:der) + b_base;
s_corregido = s_reg(izq:der) - base_local;
s_corregido = max(s_corregido, 0);  % evita áreas negativas espurias

% integración
area = trapz(t_reg(izq:der), s_corregido);

% máximo real del pico dentro de la ventana detectada
[~, idx_max] = max(s_reg(izq:der));
t_peak = t_reg(izq + idx_max - 1);

% estructurar salida
resultados = struct( ...
    't_inicio',  t_reg(izq), ...
    't_fin',     t_reg(der), ...
    'idx_inicio', i0 + izq - 1, ...
    'idx_fin',    i0 + der - 1, ...
    'area_base',  trapz(t_reg(izq:der), base_local), ...
    's_recorte',  s_corregido, ...
    't_recorte',  t_reg(izq:der) );

% --- visualización (opcional) ---
if plotear
    figure('Name', sprintf('Pico en t = %.3f min', t_peak), 'NumberTitle', 'off');
    subplot(2,1,1)
    plot(t, signal, 'Color', [0.6 0.6 0.6]); hold on
    plot(t_reg(izq:der), s_reg(izq:der), 'b', 'LineWidth', 1.5)
    plot(t_reg(izq:der), base_local, '--r', 'LineWidth', 1)
    xline(t(i0), '--k'); xline(t(i1), '--k')
    xline(t_peak, '-g', 'LineWidth', 1.2)
    legend({'señal completa', 'pico integrado', 'base local', 'ventana', '', 'centro'})
    ylabel('Señal'); xlabel('Tiempo (min)')

    subplot(2,1,2)
    fill([t_reg(izq:der); flipud(t_reg(izq:der))], ...
         [s_corregido; zeros(size(s_corregido))], ...
         [0 0.45 0.75], 'EdgeColor', 'none', 'FaceAlpha', 0.7)
    ylabel('Señal corregida'); xlabel('Tiempo (min)')
    title(sprintf('Área = %.4f  |  t_R = %.3f min', area, t_peak))
    grid on
end
end
