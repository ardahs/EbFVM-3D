function [bs_models] = Dimensionless_parameters(bs_models)
    % Initialise dimensionless parameters

    %% Update dimensionless information
    % Auxilary variables
    rb    = bs_models.modelBearing.parametersBearing.bearingRadius;
    l     = bs_models.modelBearing.parametersBearing.bearingWidth;
    c     = bs_models.modelBearing.parametersBearing.radialClearance;
    mi0   = bs_models.modelRheology.mu_0;
    rho0  = bs_models.modelRheology.rho_0;
    uent  = bs_models.modelSpeeds.Uent;
    df_q_x = bs_models.modelBearing.dimensionless.df_qX;
    df_q_z = bs_models.modelBearing.dimensionless.df_qZ;
    wj    = bs_models.modelBearing.calculationInputs.wj;
    wb    = bs_models.modelBearing.calculationInputs.wb;
    z_jp   = bs_models.modelBearing.calculationInputs.Zjp;
    z_bp   = bs_models.modelBearing.calculationInputs.Zbp;
    r     = (rb - (c / 2));
    omega = abs((wj + wb) / (2 * pi));
    if omega == 0
        omega = 1;
    end
    % Dimensionless characteristics
    bs_models.modelBearing.dimensionless.dc_OMEGA = omega;
    % Dimensionless parameters
    bs_models.modelBearing.dimensionless.dp_wj    = (wj / (2 * pi));
    bs_models.modelBearing.dimensionless.dp_wb    = (wb / (2 * pi));
    bs_models.modelBearing.dimensionless.dp_Zjp   = (z_jp / (l / 2));
    bs_models.modelBearing.dimensionless.dp_Zbp   = (z_bp / (l / 2));
    % Dimensionless factors
    bs_models.modelBearing.dimensionless.df_p     = ((mi0 * omega) * ((r / c)^2));
    bs_models.modelBearing.dimensionless.df_gamaX = ((omega) * (r / c));
    bs_models.modelBearing.dimensionless.df_gamaZ = ((omega) * (r / c));
    bs_models.modelBearing.dimensionless.df_talX  = ((mi0 * omega) * (r / c));
    bs_models.modelBearing.dimensionless.df_talZ  = ((mi0 * omega) * (r / c));
    bs_models.modelBearing.dimensionless.df_qX    = ((rho0 * omega) * (r) * (c));
    bs_models.modelBearing.dimensionless.df_qZ    = ((rho0 * omega) * (r) * (c));
    bs_models.modelBearing.dimensionless.df_QX    = (df_q_x * (r));
    bs_models.modelBearing.dimensionless.df_QZ    = (df_q_z * (l / 2));
    bs_models.modelBearing.dimensionless.df_WX    = ((mi0 * omega) * (2 * r * l) * ...
                                                    ((r / c)^2));
    bs_models.modelBearing.dimensionless.df_WY    = ((mi0 * omega) * (2 * r * l) * ...
                                                    ((r / c)^2));
    bs_models.modelBearing.dimensionless.df_WZ    = ((mi0 * omega) * (2 * r * l) * ...
                                                    ((r / c)^2));
    bs_models.modelBearing.dimensionless.df_MX    = ((mi0 * omega) * (2 * r * l) * ...
                                                    ((r / c)^2) * (l / 2));
    bs_models.modelBearing.dimensionless.df_MY    = ((mi0 * omega) * (2 * r * l) * ...
                                                    ((r / c)^2) * (l / 2));
    bs_models.modelBearing.dimensionless.df_MZ    = ((mi0 * omega) * (2 * r * l) * ...
                                                    ((r / c)^2) * (r));
    bs_models.modelBearing.dimensionless.df_FX    = ((mi0 * omega) * (2 * r * l) * ...
                                                    (r / c));
    bs_models.modelBearing.dimensionless.df_FY    = ((mi0 * omega) * (2 * r * l) * ...
                                                    (r / c));
    bs_models.modelBearing.dimensionless.df_FZ    = ((mi0 * omega) * (2 * r * l) * ...
                                                    (r / c));
    bs_models.modelBearing.dimensionless.df_TX    = ((mi0 * omega) * (2 * r * l) * ...
                                                    (r / c) * (l / 2));
    bs_models.modelBearing.dimensionless.df_TY    = ((mi0 * omega) * (2 * r * l) * ...
                                                    (r / c) * (l / 2));
    bs_models.modelBearing.dimensionless.df_TZ    = ((mi0 * omega) * (2 * r * l) * ...
                                                    (r / c) * (r));
    bs_models.modelBearing.dimensionless.df_P     = ((mi0 * omega) * (2 * r * l) * ...
                                                    (r / c) * (r) * omega);
    bs_models.modelBearing.dimensionless.df_p_GRE = (mi0 * uent * rb) / (c^2);

end
