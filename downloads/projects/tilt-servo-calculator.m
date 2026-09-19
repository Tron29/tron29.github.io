clc;
clear;
close all;

%% ---------------- INPUT VARIABLES ----------------

% ---------------- PHYSICAL CONSTANT ----------------
g = 9.81;                     
% [m/s^2] gravitational acceleration

% ---------------- GEOMETRY ----------------
% Source: SunnySky V4014 400KV datasheet + drawing
L = 0.05;                     
% [m] distance from tilt axis (y-axis) to motor axis (lever arm in x direction)

h = 0.0305;                   
% [m] motor body length (30.5 mm per V4014 datasheet)

r_motor = 0.02235;            
% [m] outer rotor radius (rotor diameter = 44.7 mm → radius = 22.35 mm)

r_prop = 0.381/2;             
% [m] propeller radius — 15 inch prop (15×5.5 recommended for 400KV)
%     15 in × 0.0254 m/in = 0.381 m diameter → radius = 0.1905 m

% ---------------- MASSES ----------------
% Source: SunnySky V4014 400KV — total weight 166 g
m_motor = 0.166;              
% [kg] total motor mass (stator + rotor + housing)

m_prop  = 0.016;              
% [kg] propeller mass (unchanged — adjust if using a different prop)

% ---------------- MOTOR MASS DISTRIBUTION ----------------
m_rotor  = 0.40 * m_motor;    
% [kg] estimated mass of rotating outer bell (rotor)
% IMPORTANT: this part spins with propeller → used in gyroscopic torque

m_stator = 0.60 * m_motor;    
% [kg] estimated mass of stationary inner part (stator)
% does NOT spin → only contributes to tilt inertia

% ---------------- MOTOR GEOMETRY (FOR INERTIA CALCULATION) ----------------
% Source: V4014 drawing — stator diameter 40 mm, rotor diameter 44.7 mm
r_stator    = 0.020;          
% [m] stator outer radius (stator diameter = 40 mm → radius = 20 mm)

r_rotor_in  = 0.020;          
% [m] inner radius of rotor bell (sits just outside stator)

r_rotor_out = r_motor;        
% [m] outer radius of rotor = 22.35 mm (motor outer surface)

% ---------------- PROPELLER OPERATING CONDITIONS ----------------
% Source: V4014 400KV test data — 15×5.5 prop @ 25V, 2600g thrust → 6926 RPM
%         Closest match to F_thrust = 13.4 N (≈ 1367 gf) operating point
RPM_prop = 6926;              
% [rpm] rotational speed of propeller during tilt
% IMPORTANT: directly affects gyroscopic torque

F_thrust = 13.4;              
% [N] thrust produced during tilt (≈ 1367 gf)
% used ONLY if thrust line is offset from tilt axis

% ---------------- TILT MOTION ----------------
theta0_deg = 0;               
% [deg] initial tilt angle (vertical configuration)

thetaf_deg = 90;              
% [deg] final tilt angle (horizontal configuration)

t_tilt = 3;                   
% [s] total time to complete tilt

use_given_alpha = false;      
% [bool] if true → use manual angular acceleration
% if false → compute from tilt time

alpha_tilt_given = 6.0;       
% [rad/s^2] manually defined tilt angular acceleration (only used if above = true)

% ---------------- LOSSES / DESIGN FACTORS ----------------
T_friction = 0.0;             
% [N*m] friction torque in bearings / mechanism

eta = 0.85;                   
% [-] mechanical efficiency (accounts for servo + linkage losses)

SF = 2.0;                     
% [-] safety factor applied to final torque

% ---------------- AERODYNAMIC EFFECT ----------------
e_thrust = 0.0;               
% [m] distance between thrust line and tilt axis
% currently assumed perfectly aligned → no contribution

%% ---------------- ANGLE CONVERSION ----------------
theta0 = deg2rad(theta0_deg);
thetaf = deg2rad(thetaf_deg);
delta_theta = thetaf - theta0;

%% ---------------- PROP SPEED ----------------
omega_prop = 2*pi*RPM_prop/60;

%% ---------------- TILT KINEMATICS ----------------
if use_given_alpha
    alpha_tilt = alpha_tilt_given;
    omega_tilt_max = alpha_tilt * t_tilt / 2;
else
    alpha_tilt = 4*delta_theta / (t_tilt^2);
    omega_tilt_max = alpha_tilt * t_tilt / 2;
end

%% ---------------- POSITIONS ----------------
x_motor = L;
z_motor = h/2;

x_prop = L;
z_prop = h;

%% ---------------- COM ----------------
x_cg = (m_motor*x_motor + m_prop*x_prop) / (m_motor + m_prop);
z_cg = (m_motor*z_motor + m_prop*z_prop) / (m_motor + m_prop);

m_total = m_motor + m_prop;
d_cg = sqrt(x_cg^2 + z_cg^2);

%% ---------------- MOTOR INERTIA MODEL ----------------
% Stator: solid cylinder approximation about its own centroid (y-axis)
I_stator_centroid_y = (1/12) * m_stator * (3*r_stator^2 + h^2);

% Rotor: hollow cylinder (annular shell) about its own centroid (y-axis)
I_rotor_centroid_y = (1/12) * m_rotor * (3*(r_rotor_in^2 + r_rotor_out^2) + h^2);

% Parallel axis shift to tilt axis
I_stator_about_tilt = I_stator_centroid_y + m_stator*(x_motor^2 + z_motor^2);
I_rotor_about_tilt  = I_rotor_centroid_y  + m_rotor*(x_motor^2 + z_motor^2);

% Total motor tilt inertia
I_motor_about_tilt = I_stator_about_tilt + I_rotor_about_tilt;

% Rotor spin inertia (hollow cylinder spinning about its own axis)
I_rotor_spin = 0.5 * m_rotor * (r_rotor_in^2 + r_rotor_out^2);

%% ---------------- PROPELLER INERTIA ----------------
% Tilt inertia of prop as point mass at its COM
I_prop_about_tilt = m_prop*(x_prop^2 + z_prop^2);

% Propeller spin inertia (thin rod model: I = 1/3 * m * r^2 per blade pair)
I_prop_spin = (1/3)*m_prop*(r_prop^2);

%% ---------------- TOTAL INERTIAS ----------------
J_tilt = I_motor_about_tilt + I_prop_about_tilt;
I_spin_total = I_prop_spin + I_rotor_spin;

%% ---------------- TORQUE COMPONENTS ----------------
T_gravity_max = m_total * g * d_cg;
T_inertial = J_tilt * alpha_tilt;
T_gyro = I_spin_total * omega_prop * omega_tilt_max;
T_thrust = F_thrust * e_thrust;
T_fric = T_friction;

T_required_raw = T_gravity_max + T_inertial + T_gyro + T_thrust + T_fric;
T_required_eff = T_required_raw / eta;
T_required_design = SF * T_required_eff;

%% ---------------- RESULTS ----------------
fprintf('==================== MOTOR =======================\n');
fprintf('Motor: SunnySky V4014 400KV\n');
fprintf('Motor mass                       = %.3f kg (%.0f g)\n', m_motor, m_motor*1000);
fprintf('Rotor diameter                   = %.1f mm\n', r_motor*2*1000);
fprintf('Stator diameter                  = %.1f mm\n', r_stator*2*1000);
fprintf('Body length                      = %.1f mm\n', h*1000);
fprintf('Prop RPM (operating)             = %.0f RPM\n', RPM_prop);
fprintf('==================================================\n');
fprintf('\n');
fprintf('==================== RESULTS ====================\n');
fprintf('Motor tilt inertia               = %.6e kg*m^2\n', I_motor_about_tilt);
fprintf('Prop tilt inertia                = %.6e kg*m^2\n', I_prop_about_tilt);
fprintf('Total tilt inertia J_tilt        = %.6e kg*m^2\n', J_tilt);
fprintf('\n');
fprintf('Rotor spin inertia               = %.6e kg*m^2\n', I_rotor_spin);
fprintf('Propeller spin inertia           = %.6e kg*m^2\n', I_prop_spin);
fprintf('Total spinning inertia           = %.6e kg*m^2\n', I_spin_total);
fprintf('\n');
fprintf('Gravity torque (max)             = %.6f N*m\n', T_gravity_max);
fprintf('Inertial torque                  = %.6f N*m\n', T_inertial);
fprintf('Gyroscopic torque                = %.6f N*m\n', T_gyro);
fprintf('Thrust offset torque             = %.6f N*m\n', T_thrust);
fprintf('Friction torque                  = %.6f N*m\n', T_fric);
fprintf('\n');
fprintf('Raw required torque              = %.6f N*m\n', T_required_raw);
fprintf('Required torque w/ efficiency    = %.6f N*m\n', T_required_eff);
fprintf('Design torque w/ safety factor   = %.6f N*m\n', T_required_design);
fprintf('=================================================\n');