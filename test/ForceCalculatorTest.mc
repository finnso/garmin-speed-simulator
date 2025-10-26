using Toybox.Test;
using Toybox.Lang;
using Toybox.Math;

(:test)
class ForceCalculatorTest {
    
    // Test air resistance calculation
    (:test)
    function testAirResistance(logger) {
        var speed = 10.0;  // m/s
        var frontalArea = 0.4;  // m²
        
        var airResistance = ForceCalculator.calculateAirResistance(speed, frontalArea);
        
        // F_air = 0.5 * 1.225 * 0.4 * 10² = 24.5N
        var expected = 0.5 * 1.225 * frontalArea * speed * speed;
        
        Test.assertEqual(airResistance, expected);
        logger.debug("Air resistance at 10 m/s: " + airResistance + " N");
        
        return true;
    }
    
    // Test air resistance increases with speed squared
    (:test)
    function testAirResistanceSpeedSquared(logger) {
        var frontalArea = 0.4;
        
        var resistance5 = ForceCalculator.calculateAirResistance(5.0, frontalArea);
        var resistance10 = ForceCalculator.calculateAirResistance(10.0, frontalArea);
        
        // Doubling speed should quadruple resistance
        var ratio = resistance10 / resistance5;
        Test.assert(ratio > 3.9 && ratio < 4.1);  // Allow small floating point error
        
        logger.debug("Resistance at 5 m/s: " + resistance5 + " N");
        logger.debug("Resistance at 10 m/s: " + resistance10 + " N");
        logger.debug("Ratio: " + ratio);
        
        return true;
    }
    
    // Test rolling resistance calculation
    (:test)
    function testRollingResistance(logger) {
        var mass = 83.0;  // kg (rider + bike)
        var gradientRad = 0.0;  // flat
        
        var rollingResistance = ForceCalculator.calculateRollingResistance(mass, gradientRad);
        
        // F_roll = 0.004 * 83 * 9.81 * cos(0) ≈ 3.26N
        Test.assert(rollingResistance > 3.2);
        Test.assert(rollingResistance < 3.3);
        
        logger.debug("Rolling resistance: " + rollingResistance + " N");
        
        return true;
    }
    
    // Test gravity force calculation
    (:test)
    function testGravityForce(logger) {
        var mass = 83.0;  // kg
        
        // Flat gradient (0 degrees)
        var gradientRadFlat = 0.0;
        var gravityFlat = ForceCalculator.calculateGravityForce(mass, gradientRadFlat);
        
        // Should be near zero on flat
        Test.assert(gravityFlat.abs() < 0.1);
        
        // Uphill gradient (5% ≈ 2.86 degrees ≈ 0.05 radians)
        var gradientRadUphill = Math.atan(0.05);
        var gravityUphill = ForceCalculator.calculateGravityForce(mass, gradientRadUphill);
        
        // Should be positive (resisting forward motion)
        Test.assert(gravityUphill > 0);
        
        logger.debug("Gravity force (flat): " + gravityFlat + " N");
        logger.debug("Gravity force (5% uphill): " + gravityUphill + " N");
        
        return true;
    }
    
    // Test total resistance calculation
    (:test)
    function testTotalResistance(logger) {
        var speed = 10.0;
        var frontalArea = 0.4;
        var mass = 83.0;
        var gradientRad = 0.0;
        
        var totalResistance = ForceCalculator.calculateTotalResistance(
            speed, frontalArea, mass, gradientRad
        );
        
        // Total should be sum of all forces
        var air = ForceCalculator.calculateAirResistance(speed, frontalArea);
        var rolling = ForceCalculator.calculateRollingResistance(mass, gradientRad);
        var gravity = ForceCalculator.calculateGravityForce(mass, gradientRad);
        var expected = air + rolling + gravity;
        
        Test.assertEqual(totalResistance, expected);
        logger.debug("Total resistance: " + totalResistance + " N");
        
        return true;
    }
}

