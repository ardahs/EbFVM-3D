function [bs_models] = updateSurfaceVelocity(bs_models)
    % Convert rotational speeds to linear velocities.

    %% Convert velocity parameters to m/s
    bs_models.modelSpeeds.Uj = bs_models.modelSpeeds.Uj * ...
        bs_models.modelBearing.parametersBearing.bearingRadius * (2 * pi) / 60;
    bs_models.modelSpeeds.Ub = bs_models.modelSpeeds.Ub * ...
        bs_models.modelBearing.parametersBearing.bearingRadius * (2 * pi) / 60;
    bs_models.modelSpeeds.Vj = bs_models.modelSpeeds.Vj * ...
        bs_models.modelBearing.parametersBearing.bearingRadius * (2 * pi) / 60;
    bs_models.modelSpeeds.Vb = bs_models.modelSpeeds.Vb * ...
        bs_models.modelBearing.parametersBearing.bearingRadius * (2 * pi) / 60;

    %% Entrainment speeds
    bs_models.modelSpeeds.Uent = ...
        (bs_models.modelSpeeds.Uj + bs_models.modelSpeeds.Ub) / 2;
    bs_models.modelSpeeds.Vent = ...
        (bs_models.modelSpeeds.Vj + bs_models.modelSpeeds.Vb) / 2;

    %% Sliding speeds
    bs_models.modelSpeeds.Us = bs_models.modelSpeeds.Uj - bs_models.modelSpeeds.Ub;
    bs_models.modelSpeeds.Vs = bs_models.modelSpeeds.Vj - bs_models.modelSpeeds.Vb;

end
