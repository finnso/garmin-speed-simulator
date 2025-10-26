using Toybox.Lang;

module PhysicsConstants {
    // Physics constants
    const GRAVITY = 9.81;               // m/s^2
    const AIR_DENSITY = 1.225;          // kg/m^3 at sea level
    const ROLLING_COEFFICIENT = 0.004;  // typical for road bike tires
    
    // Smoothing factors for speed calculations
    const SMOOTHING_FACTOR_OLD = 0.7;
    const SMOOTHING_FACTOR_NEW = 0.3;
    
    // FIT file native field numbers
    // Use enhanced_speed (73) rather than deprecated speed (6)
    const SPEED_NATIVE_NUM = 73;           // Enhanced speed native field number
    const DISTANCE_NATIVE_NUM = 5;         // Distance's native field number
    const ASCENT_NATIVE_NUM = 28;          // Ascent's native field number
    
    // Performance settings
    const PHYSICS_ITERATIONS = 3;          // Reduced from 5 for performance
    
    // Validation limits
    const MAX_SPEED = 30.0;                // ~108 km/h
    const MIN_SPEED = 0.0;
    const MAX_GRADIENT = 45.0;             // Maximum realistic gradient
    const MIN_GRADIENT = -45.0;
    const MAX_POWER = 3000;                // Maximum realistic power (watts)
    const MAX_CADENCE = 200;               // Maximum realistic cadence (rpm)
}

