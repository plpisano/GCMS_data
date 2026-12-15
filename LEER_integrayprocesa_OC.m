load ejet; load muestras;
area = integra_pico(C1_2_bc,ejet,1034,50);

area = integra_pico(C2_T0_10, ejet, 850)      % pico en x=850
area = integra_pico(C2_T0_10, ejet, 1034, 40)  % mismo centro, ventana más chica
area = integra_pico(C2_T0_10, ejet, 1034, 60, false)  % sin figura


procesa_todas.m
% guarda como PNG en figuras_picos/, y la cierra antes de pasar a la siguiente
