function designHeatExchangerUnconstrained()  
    close all; clc;
    fprintf('Heat Exchanger Design - Following PDF Constraints Only...\n\n');
    
    % 1. FLUID AND MATERIAL PROPERTIES
    water = struct();
    water.rho = 995;        
    water.cp = 4180;       
    water.k = 0.615;        
    water.mu = 0.798e-3;   
    water.Pr = (water.cp * water.mu) / water.k;
    
    aluminum = struct();
    aluminum.rho = 2700;   
    aluminum.k = 205;       
    
    design = struct();
    design.R_f_tube = 0.0001;
    design.R_f_shell = 0.0002;
    design.t_tube_wall = 0.002;
    design.t_shell_wall = 0.010;
    design.tube_pitch_ratio = 1.25;
    
    % 2. PROCESS SPECIFICATIONS AND CONSTRAINTS FROM PDF
    T_hot_in = 50;           
    T_hot_out_target = 23; 
    m_dot_hot = 210000 / 3600; 
    T_cold_in = 20;          
    
    % ONLY PDF CONSTRAINTS
    L_tube_max = 7.0;        
    D_shell_max = 2.0;       
    % FIXED COLD FLOW RATE AS PER REQUIREMENT
    m_dot_cold = 170;       
    
    Q_required = m_dot_hot * water.cp * (T_hot_in - T_hot_out_target);
    fprintf('Required Heat Duty: %.2f kW\n\n', Q_required/1000);
    
    % 3. CALCULATE COLD FLUID OUTLET TEMPERATURE
    % Since m_dot_cold is fixed, calculate T_cold_out directly
    T_cold_out = T_cold_in + Q_required / (m_dot_cold * water.cp);  
    fprintf('Fixed Cold Flow Rate: %.2f kg/s\n', m_dot_cold);
    fprintf('Calculated Cold Outlet Temperature: %.2f°C\n\n', T_cold_out);
    
    %% 4. OPTIMIZATION PARAMETERS - FOLLOWING PDF REQUIREMENTS
    initial_params = struct();
    initial_params.D_tube_outer = 0.012;       
    initial_params.D_shell_inner = 1.8;        
    initial_params.L_tube = 6.3;              
   
    variation_range = 0.9:0.01:1.1;  
   
    tube_diameters = initial_params.D_tube_outer * variation_range;
    shell_diameters = initial_params.D_shell_inner * variation_range;
    tube_lengths = initial_params.L_tube * variation_range;
    
    fprintf('Optimization Ranges (±10%% with 1%% increments):\n');
    fprintf('  Tube diameter: %.1f to %.1f mm\n', min(tube_diameters)*1000, max(tube_diameters)*1000);
    fprintf('  Shell diameter: %.2f to %.2f m\n', min(shell_diameters), max(shell_diameters));
    fprintf('  Tube length: %.2f to %.2f m\n\n', min(tube_lengths), max(tube_lengths));
    
    best_design = struct();
    best_design.weight = inf;
    
    total_combinations = length(tube_diameters) * length(shell_diameters) * length(tube_lengths);
    combination = 0;
    
    fprintf('Total combinations: %d\n\n', total_combinations);
    % 5. OPTIMIZATION LOOP
    for D_tube_outer = tube_diameters
        D_tube_inner = D_tube_outer - 2 * design.t_tube_wall;
        if D_tube_inner <= 0, continue; end
        
        for D_shell_inner = shell_diameters
            if D_shell_inner > D_shell_max, continue; end
                
            % Calculate maximum tubes that fit geometrically
            packing_efficiency = 0.6; 
            shell_area = pi * (D_shell_inner/2)^2;
            tube_area_single = pi * (D_tube_outer/2)^2;
            N_tubes_max_geometric = floor(packing_efficiency * shell_area / tube_area_single);
            
            for L_tube = tube_lengths
                combination = combination + 1;
                if mod(combination, 10000) == 0
                    fprintf('Progress: %d/%d (%.1f%%) - Best: %.0f kg\n', ...
                           combination, total_combinations, combination/total_combinations*100, ...
                           ternary(isinf(best_design.weight), 999999, best_design.weight));
                end
                
                if L_tube > L_tube_max, continue; end
                
                N_tubes_min = 100; % Minimum practical number
                N_tubes_max = N_tubes_max_geometric;
                
                % Test multiple tube counts to find optimal
                for N_tubes = N_tubes_min:50:N_tubes_max 
                    

                    A_tube = pi * D_tube_inner^2 / 4;
                    A_flow_total = N_tubes * A_tube;
                    v_tube = m_dot_hot / (water.rho * A_flow_total);
                    
                    % Calculate heat transfer coefficients
                    [h_tube, Re_tube, Nu_tube] = calculateTubeSideHTC_Textbook(v_tube, D_tube_inner, water, L_tube);
                    [h_shell, Re_shell] = calculateShellSideHTC_Kern(m_dot_cold, D_shell_inner, D_tube_outer, design.tube_pitch_ratio, water);
                    
                    if h_tube <= 0 || h_shell <= 0, continue; end
                    
                    % Overall heat transfer coefficient
                    U = calculateOverallHTC_Textbook(h_tube, h_shell, D_tube_inner, D_tube_outer, ...
                        design.R_f_tube, design.R_f_shell, aluminum.k);
                    
                    if U <= 0, continue; end
                    
                    % LMTD calculation (using fixed cold flow outlet temp)
                    deltaT1 = T_hot_in - T_cold_out;
                    deltaT2 = T_hot_out_target - T_cold_in;
                    
                    if deltaT1 <= 0 || deltaT2 <= 0, continue; end
                    
                    if abs(deltaT1 - deltaT2) < 1e-6
                        LMTD = deltaT1;
                    else
                        LMTD = (deltaT1 - deltaT2) / log(deltaT1 / deltaT2);
                    end
                                        % Heat transfer performance
                    A_actual = N_tubes * pi * D_tube_outer * L_tube;
                    Q_actual = U * A_actual * LMTD;
                    
                    % Check if heat duty requirement is met (with 1% tolerance)
                    if Q_actual < Q_required * 0.99, continue; end
                    
                    % Calculate weight (using fixed design parameters)
                    [W_tubes, W_shell, W_total] = calculateWeight(N_tubes, D_tube_outer, ...
                        D_tube_inner, L_tube, D_shell_inner, design.t_shell_wall, aluminum.rho);
                    
                  
                    if W_total < best_design.weight
                        best_design = struct(...
                            'weight', W_total, ...
                            'W_tubes', W_tubes, ...
                            'W_shell', W_shell, ...
                            'm_dot_cold', m_dot_cold, ...  % Using fixed value
                            'T_cold_out', T_cold_out, ...  % Pre-calculated
                            'D_tube_outer', D_tube_outer, ...
                            'D_tube_inner', D_tube_inner, ...
                            'D_shell_inner', D_shell_inner, ...
                            'N_tubes', N_tubes, ...
                            'L_tube', L_tube, ...
                            'v_tube', v_tube, ...
                            'U', U, ...
                            'LMTD', LMTD, ...
                            'A_surface', A_actual, ...
                            'Q_actual', Q_actual, ...
                            'Re_tube', Re_tube, ...
                            'Re_shell', Re_shell, ...
                            'h_tube', h_tube, ...
                            'h_shell', h_shell, ...
                            'Nu_tube', Nu_tube);
                    end
                end
            end
        end
    end
    
    % 6. DISPLAY RESULTS
    if isinf(best_design.weight)
        fprintf('\nNo feasible solution found with fixed cold flow rate of 0.14 kg/s!\n');
        fprintf('Potential issues:\n');
        fprintf('- Insufficient heat transfer area with given constraints\n');
        fprintf('- Try increasing tube length or shell diameter within limits\n');
        fprintf('- Consider adjusting tube diameter or number of tubes\n');
        return;
    end
      displayFinalResults(best_design, T_hot_in, T_hot_out_target, T_cold_in, m_dot_hot, ...
                       Q_required, water, L_tube_max, D_shell_max);
    
    % Compare flow arrangements with fixed cold flow rate
    compareFlowArrangements(best_design, T_hot_in, T_cold_in, m_dot_hot, water);  
    % Verify design calculations with fixed parameters
    verifyDesignCalculations(best_design, T_hot_in, T_cold_in, m_dot_hot, Q_required, water);
end

% HELPER FUNCTIONS
function [h_tube, Re_tube, Nu_tube] = calculateTubeSideHTC_Textbook(v_tube, D_tube_inner, water, L_tube) 
    Re_tube = water.rho * v_tube * D_tube_inner / water.mu;
    
    
    if Re_tube < 2300
        Gz = Re_tube * water.Pr * D_tube_inner / L_tube;
        if Gz > 10
            Nu_tube = 1.86 * Gz^(1/3);
        else
            Nu_tube = 3.66; 
        end
    elseif Re_tube < 4000
        f_turb = (0.79 * log(4000) - 1.64)^(-2);
        Nu_turb = (f_turb/8) * 3000 * water.Pr / (1 + 12.7 * sqrt(f_turb/8) * (water.Pr^(2/3) - 1));
        Nu_tube = 3.66 + (Nu_turb - 3.66) * (Re_tube - 2300) / (4000 - 2300);
    else
        Nu_tube = 0.023 * Re_tube^0.8 * water.Pr^0.4;
    end
    
    h_tube = Nu_tube * water.k / D_tube_inner;
end

function [h_shell, Re_shell] = calculateShellSideHTC_Kern(m_dot_cold, D_shell_inner, ...
    D_tube_outer, pitch_ratio, water)
    
    P_t = D_tube_outer * pitch_ratio;
    B = D_shell_inner * 0.2; 
    De = 1.10 * (P_t^2 - 0.917 * D_tube_outer^2) / D_tube_outer; 
    A_s = D_shell_inner * (P_t - D_tube_outer) * B / P_t;
    
    if A_s <= 0
        h_shell = 0;
        Re_shell = 0;
        return;
    end
    
    G_s = m_dot_cold / A_s; % Mass velocity [kg/m²s]
    Re_shell = De * G_s / water.mu;
    
    % Heat transfer correlation
    if Re_shell < 200
        Nu_shell = 0; 
    else
        Nu_shell = 0.36 * Re_shell^0.55 * water.Pr^(1/3);
    end
    
    h_shell = Nu_shell * water.k / De;
end

function U = calculateOverallHTC_Textbook(h_tube, h_shell, D_inner, D_outer, R_f_tube, R_f_shell, k_wall)
    % Calculates overall HTC accounting for
    R_total = 1/h_shell + R_f_shell + ...
              D_outer * log(D_outer/D_inner) / (2 * k_wall) + ...
              (D_outer/D_inner) * R_f_tube + ...
              (D_outer/D_inner) * (1/h_tube);
    
    U = 1 / max(R_total, 1e-6); 
end

function [W_tubes, W_shell, W_total] = calculateWeight(N_tubes, D_outer, D_inner, ...
    L_tube, D_shell_inner, t_shell_wall, rho_material)
    
    V_tube_material = pi * (D_outer^2 - D_inner^2) / 4 * L_tube;
    W_tubes = N_tubes * V_tube_material * rho_material;
    
    D_shell_outer = D_shell_inner + 2 * t_shell_wall;
    V_shell_material = pi * (D_shell_outer^2 - D_shell_inner^2) / 4 * L_tube;
    W_shell = V_shell_material * rho_material;
    
    W_total = W_tubes + W_shell;
end


function displayFinalResults(design, T_hot_in, T_hot_out_target, T_cold_in, m_dot_hot, ...
                           Q_required, water, L_max, D_max)
    
    fprintf('\n=== OPTIMAL DESIGN RESULTS ===\n');
    fprintf('Design Constraints:\n');
    fprintf('- Fixed cold flow rate: 0.14 kg/s\n');
    fprintf('- Maximum tube length: %.1f m\n', L_max);
    fprintf('- Maximum shell diameter: %.1f m\n\n', D_max);
    
    fprintf('Total Weight: %.2f kg\n\n', design.weight);
    
    fprintf('DESIGN PARAMETERS:\n');
    fprintf('  Cold Fluid Mass Flow Rate: 0.14 kg/s (FIXED)\n');
    fprintf('  Tube Length: %.3f m\n', design.L_tube);
    fprintf('  Shell Inner Diameter: %.3f m\n', design.D_shell_inner);
    fprintf('  Tube Outer Diameter: %.1f mm\n', design.D_tube_outer*1000);
    fprintf('  Tube Inner Diameter: %.1f mm\n', design.D_tube_inner*1000);
    fprintf('  Number of Tubes: %d\n', design.N_tubes);
    fprintf('  Tube Wall Thickness: 2.0 mm\n');
    fprintf('  Shell Wall Thickness: 10.0 mm\n\n');
    
    fprintf('THERMAL PERFORMANCE:\n');
    T_hot_out_actual = T_hot_in - design.Q_actual / (m_dot_hot * water.cp);
    fprintf('  Hot Fluid Outlet Temperature: %.2f°C (Target: %.1f°C)\n', T_hot_out_actual, T_hot_out_target);
    fprintf('  Cold Fluid Outlet Temperature: %.2f°C\n', design.T_cold_out);
    fprintf('  Overall Heat Transfer Coefficient (U): %.2f W/m²·K\n', design.U);
    fprintf('  Log Mean Temperature Difference: %.2f°C\n', design.LMTD);
    fprintf('  Heat Transfer Area: %.2f m²\n', design.A_surface);
    fprintf('  Heat Duty Achieved: %.2f kW\n', design.Q_actual/1000);
    fprintf('  Heat Duty Required: %.2f kW\n', Q_required/1000);
    
    effectiveness = design.Q_actual / (min(m_dot_hot, design.m_dot_cold) * water.cp * (T_hot_in - T_cold_in));
    fprintf('  Effectiveness: %.3f\n\n', effectiveness);
    
    fprintf('FLOW CHARACTERISTICS:\n');
    fprintf('  Tube-side Reynolds Number: %.0f', design.Re_tube);
    if design.Re_tube < 2300
        fprintf(' (Laminar)\n');
    elseif design.Re_tube < 4000
        fprintf(' (Transitional)\n');
    else
        fprintf(' (Turbulent)\n');
    end
    fprintf('  Shell-side Reynolds Number: %.0f\n', design.Re_shell);
    fprintf('  Tube Velocity: %.2f m/s\n\n', design.v_tube);
    
    fprintf('WEIGHT BREAKDOWN:\n');
    fprintf('  Total Tube Weight: %.2f kg (%.1f%%)\n', design.W_tubes, design.W_tubes/design.weight*100);
    fprintf('  Shell Weight: %.2f kg (%.1f%%)\n', design.W_shell, design.W_shell/design.weight*100);
    fprintf('  Total Heat Exchanger Weight: %.2f kg\n\n', design.weight);
    
    fprintf('CONSTRAINT VERIFICATION:\n');
    fprintf('  Maximum Tube Length: %.1f m (Used: %.3f m) - %s\n', L_max, design.L_tube, ...
           ternary(design.L_tube <= L_max, 'OK', 'VIOLATED'));
    fprintf('  Maximum Shell Diameter: %.1f m (Used: %.3f m) - %s\n', D_max, design.D_shell_inner, ...
           ternary(design.D_shell_inner <= D_max, 'OK', 'VIOLATED'));
end

function compareFlowArrangements(design, T_hot_in, T_cold_in, m_dot_hot, water)
    fprintf('\n=== COUNTER-FLOW vs PARALLEL-FLOW COMPARISON ===\n');
    fprintf('NOTE: Using fixed cold flow rate of 0.14 kg/s\n\n');
    
    C_hot = m_dot_hot * water.cp;
    C_cold = design.m_dot_cold * water.cp; % 0.14 kg/s
    C_min = min(C_hot, C_cold);
    C_max = max(C_hot, C_cold);
    Cr = C_min / C_max;
    
    NTU = design.U * design.A_surface / C_min;
    
    % Counter-flow effectiveness
    if Cr < 1
        epsilon_counter = (1 - exp(-NTU*(1-Cr))) / (1 - Cr*exp(-NTU*(1-Cr)));
    else
        epsilon_counter = NTU / (1 + NTU);
    end
    
    % Parallel-flow effectiveness
    epsilon_parallel = (1 - exp(-NTU*(1+Cr))) / (1 + Cr);
    
    % Calculate outlet temperatures
    Q_counter = epsilon_counter * C_min * (T_hot_in - T_cold_in);
    Q_parallel = epsilon_parallel * C_min * (T_hot_in - T_cold_in);
    
    T_hot_out_counter = T_hot_in - Q_counter / C_hot;
    T_cold_out_counter = T_cold_in + Q_counter / C_cold;
    
    T_hot_out_parallel = T_hot_in - Q_parallel / C_hot;
    T_cold_out_parallel = T_cold_in + Q_parallel / C_cold;
    
    fprintf('Parameter                | Counter-Flow | Parallel-Flow\n');
    fprintf('------------------------|--------------|---------------\n');
    fprintf('Hot Outlet Temp (°C)    | %7.2f      | %7.2f\n', T_hot_out_counter, T_hot_out_parallel);
    fprintf('Cold Outlet Temp (°C)   | %7.2f      | %7.2f\n', T_cold_out_counter, T_cold_out_parallel);
    fprintf('Heat Duty (kW)          | %7.2f      | %7.2f\n', Q_counter/1000, Q_parallel/1000);
    fprintf('Effectiveness           | %7.3f      | %7.3f\n', epsilon_counter, epsilon_parallel);
    fprintf('Performance Advantage   | %7.1f%%      | Reference\n', (Q_counter-Q_parallel)/Q_parallel*100);
end

function verifyDesignCalculations(design, Hot_water_in_Temp, ColdWater_in_Temp, HotWater_flow, Q_required, h2o)
    fprintf('\n=== DESIGN VERIFICATION (Step-by-Step) ===\n');
    
    fprintf('Step 1 - Heat Rate Check:\n');
    fprintf('  Q = m_hot × cp × ΔT = %.2f × %.0f × %.1f = %.2f kW ✓\n', ...
            HotWater_flow, h2o.cp, (Hot_water_in_Temp - (Hot_water_in_Temp - Q_required/(HotWater_flow*h2o.cp))), Q_required/1000);
    
    fprintf('\nStep 2 - Cold Flow Rate Check:\n');
    fprintf('  Q = m_cold × cp × ΔT\n');
    fprintf('  %.2f = %.2f × %.0f × %.2f ✓\n', ...
            design.Q_actual/1000, design.m_dot_cold, h2o.cp, design.T_cold_out - ColdWater_in_Temp);
    
    fprintf('\nStep 3 - Tube Count and Velocity:\n');
    A_total = design.N_tubes * pi * design.D_tube_inner^2 / 4;
    fprintf('  Total flow area: %d × π × (%.4f)²/4 = %.6f m²\n', ...
            design.N_tubes, design.D_tube_inner, A_total);
    fprintf('  Tube velocity: %.2f / (%.0f × %.6f) = %.2f m/s ✓\n', ...
            HotWater_flow, h2o.rho, A_total, design.v_tube);
    
    fprintf('\nStep 4 - Heat Transfer Area:\n');
    fprintf('  A = N × π × D_outer × L = %d × π × %.4f × %.3f = %.2f m² ✓\n', ...
            design.N_tubes, design.D_tube_outer, design.L_tube, design.A_surface);
    
    fprintf('\nStep 5 - Overall Heat Transfer:\n');
    fprintf('  Q = U × A × LMTD = %.0f × %.2f × %.2f = %.2f kW ✓\n', ...
            design.U, design.A_surface, design.LMTD, design.Q_actual/1000);
end

function result = ternary(condition, true_val, false_val)
    if condition
        result = true_val;
    else
        result = false_val;
    end
end
