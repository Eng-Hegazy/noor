import 'dart:math' as math;

/// Complete 3D geomagnetic field vector and derivative components
/// as defined by the NOAA/NCEI World Magnetic Model.
class GeomagneticFieldResult {
  const GeomagneticFieldResult({
    required this.x,
    required this.y,
    required this.z,
    required this.h,
    required this.f,
    required this.inclinationDeg,
    required this.declinationDeg,
  });

  /// Northward component in nanoteslas (nT) relative to True Geodetic North.
  final double x;

  /// Eastward component in nanoteslas (nT) relative to True Geodetic North.
  final double y;

  /// Downward component in nanoteslas (nT) perpendicular to the WGS-84 ellipsoid.
  final double z;

  /// Horizontal magnetic intensity in nanoteslas (nT): sqrt(x^2 + y^2).
  final double h;

  /// Total magnetic field intensity in nanoteslas (nT): sqrt(h^2 + z^2).
  final double f;

  /// Magnetic dip / inclination angle in degrees [-90°, +90°].
  final double inclinationDeg;

  /// Magnetic declination angle in degrees [-180°, +180°].
  /// Positive (+) = East, Negative (-) = West.
  final double declinationDeg;
}

/// Astronomical and geomagnetic calculation engine for accurate Qibla orientation.
///
/// Provenance, Citations, and Licensing:
/// - True Geodetic Bearing: Great-circle initial forward azimuth on the WGS-84 / spherical
///   geoid to the Holy Kaaba (21.422487° N, 39.826206° E) relative to **True Geodetic North**.
/// - Geomagnetic Model: Official Degree-12 Spherical Harmonic expansion of the World
///   Magnetic Model 2025 (WMM2025, Base Epoch 2025.0, covering 2025.0 to 2030.0), produced
///   jointly by NOAA National Centers for Environmental Information (NCEI, USA) and the
///   British Geological Survey (BGS, UK).
///   Compilation Date: November 13, 2024.
///   Technical Report: The US/UK World Magnetic Model for 2025–2030 (NOAA NCEI & BGS).
///   U.S. Government work in the Public Domain (17 U.S.C. § 105).
/// - Algorithmic Formulation:
///   Schmidt quasi-normalized Legendre polynomial expansion and WGS-84 geocentric-to-geodetic
///   coordinate transformation following the authoritative formulation in the Android Open
///   Source Project (AOSP) `android.hardware.GeomagneticField`
///   (Apache License 2.0, Copyright 2009 The Android Open Source Project).
/// - Sensor Integration Reference:
///   On supported Android devices, `Sensor.TYPE_ROTATION_VECTOR` via `flutter_compass`
///   outputs azimuth relative to **Magnetic North** (Magnetic Heading). To align with the
///   True North Qibla bearing, the magnetic declination is added **exactly once**:
///   `True Heading = (Magnetic Heading + Declination + 360) % 360`.
///   The needle deflection angle is `True Qibla Bearing - True Heading`.
///
/// Sensor & Physical Limitations:
/// - Global geomagnetic models calculate the core and secular variation field. Local ferromagnetic
///   materials (iron rebar in concrete walls, structural steel, vehicles), magnetic phone cases,
///   and indoor electrical fields can induce local magnetic anomalies.
/// - The compass heading depends on hardware magnetometer calibration (figure-8 motion).
class GeomagneticService {
  static const double kaabaLat = 21.422487;
  static const double kaabaLng = 39.826206;

  // WGS-84 ellipsoid and geomagnetic reference constants
  static const double _earthSemiMajorAxisKm = 6378.137;
  static const double _earthSemiMinorAxisKm = 6356.7523142;
  static const double _earthReferenceRadiusKm = 6371.2;

  // Official WMM2025 Base Epoch: 2025.0 (2025-01-01T00:00:00Z)
  static const double _modelEpoch = 2025.0;

  /// Calculates True Initial Geodetic Forward Azimuth to the Kaaba in degrees [0, 360).
  ///
  /// Reference: 0° = True Geodetic North, 90° = True East, 180° = True South, 270° = True West.
  static double calculateTrueQiblaBearing(double latitude, double longitude) {
    final phi1 = latitude * (math.pi / 180.0);
    final lambda1 = longitude * (math.pi / 180.0);
    const phi2 = kaabaLat * (math.pi / 180.0);
    const lambda2 = kaabaLng * (math.pi / 180.0);

    final dLambda = lambda2 - lambda1;
    final y = math.sin(dLambda) * math.cos(phi2);
    final x = math.cos(phi1) * math.sin(phi2) -
        math.sin(phi1) * math.cos(phi2) * math.cos(dLambda);

    final bearingRad = math.atan2(y, x);
    return (bearingRad * (180.0 / math.pi) + 360.0) % 360.0;
  }

  /// Calculates great-circle distance to the Kaaba in kilometers via Haversine.
  static double distanceToKaabaKm(double latitude, double longitude) {
    const double r = 6371.0; // Earth mean radius in km

    final dLat = (kaabaLat - latitude) * (math.pi / 180.0);
    final dLon = (kaabaLng - longitude) * (math.pi / 180.0);

    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(latitude * (math.pi / 180.0)) *
            math.cos(kaabaLat * (math.pi / 180.0)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);

    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return r * c;
  }

  /// Returns true if coordinates are within 1km of the Holy Kaaba in Makkah.
  static bool isAtHaram(double latitude, double longitude) {
    return distanceToKaabaKm(latitude, longitude) < 1.0;
  }

  /// Converts a [DateTime] to decimal years (e.g. 2025.0 for 2025-01-01, 2027.5 for mid-2027),
  /// correctly accounting for leap years.
  static double decimalYear(DateTime date) {
    final utc = date.toUtc();
    final startOfYear = DateTime.utc(utc.year, 1, 1);
    final startOfNextYear = DateTime.utc(utc.year + 1, 1, 1);
    final yearDurationMs =
        startOfNextYear.difference(startOfYear).inMilliseconds;
    final elapsedMs = utc.difference(startOfYear).inMilliseconds;
    return utc.year + (elapsedMs / yearDurationMs);
  }

  /// Calculates complete geomagnetic field vector components at [latitude] and [longitude]
  /// using the degree-12 spherical harmonic expansion of NOAA WMM2025.
  ///
  /// - [altitudeMeters] is height above the WGS-84 ellipsoid in meters (default 0.0).
  /// - [date] is the observation date (defaults to [DateTime.now]).
  static GeomagneticFieldResult getField(
    double latitude,
    double longitude, {
    double altitudeMeters = 0.0,
    DateTime? date,
  }) {
    final time = date ?? DateTime.now();
    final yearsSinceBase = decimalYear(time) - _modelEpoch;

    // Clamp latitude slightly away from exact poles to avoid trigonometric singularities
    final clampedLat = latitude.clamp(-90.0 + 1e-5, 90.0 - 1e-5);

    // Normalize longitude to [-180, 180]
    var normLng = longitude;
    while (normLng > 180.0) {
      normLng -= 360.0;
    }
    while (normLng < -180.0) {
      normLng += 360.0;
    }

    final geocentric = _computeGeocentricCoordinates(
      clampedLat,
      normLng,
      altitudeMeters,
    );

    const maxN = 13; // Degree 12 expansion (size 13 for 0..12)
    final legendre = _WmmLegendreTable(
      maxN - 1,
      (math.pi / 2.0) - geocentric.latitudeRad,
    );

    final relativeRadiusPower = List<double>.filled(maxN + 2, 0.0);
    relativeRadiusPower[0] = 1.0;
    relativeRadiusPower[1] = _earthReferenceRadiusKm / geocentric.radiusKm;
    for (int i = 2; i < relativeRadiusPower.length; i++) {
      relativeRadiusPower[i] =
          relativeRadiusPower[i - 1] * relativeRadiusPower[1];
    }

    final sinMLon = List<double>.filled(maxN, 0.0);
    final cosMLon = List<double>.filled(maxN, 0.0);
    sinMLon[0] = 0.0;
    cosMLon[0] = 1.0;
    sinMLon[1] = math.sin(geocentric.longitudeRad);
    cosMLon[1] = math.cos(geocentric.longitudeRad);

    for (int m = 2; m < maxN; m++) {
      final x = m >> 1;
      sinMLon[m] =
          sinMLon[m - x] * cosMLon[x] + cosMLon[m - x] * sinMLon[x];
      cosMLon[m] =
          cosMLon[m - x] * cosMLon[x] - sinMLon[m - x] * sinMLon[x];
    }

    final inverseCosLatitude = 1.0 / math.cos(geocentric.latitudeRad);

    double gcX = 0.0; // Geocentric northward component
    double gcY = 0.0; // Geocentric eastward component
    double gcZ = 0.0; // Geocentric downward component

    for (int n = 1; n < maxN; n++) {
      for (int m = 0; m <= n; m++) {
        final g = _gCoeff[n][m] + yearsSinceBase * _deltaG[n][m];
        final h = _hCoeff[n][m] + yearsSinceBase * _deltaH[n][m];

        gcX += relativeRadiusPower[n + 2] *
            (g * cosMLon[m] + h * sinMLon[m]) *
            legendre.pDeriv[n][m] *
            _schmidtQuasiNormFactors[n][m];

        gcY += relativeRadiusPower[n + 2] *
            m *
            (g * sinMLon[m] - h * cosMLon[m]) *
            legendre.p[n][m] *
            _schmidtQuasiNormFactors[n][m] *
            inverseCosLatitude;

        gcZ -= (n + 1) *
            relativeRadiusPower[n + 2] *
            (g * cosMLon[m] + h * sinMLon[m]) *
            legendre.p[n][m] *
            _schmidtQuasiNormFactors[n][m];
      }
    }

    // Rotate back from geocentric spherical frame to geodetic frame
    final latDiffRad =
        (clampedLat * (math.pi / 180.0)) - geocentric.latitudeRad;
    final geodeticX = gcX * math.cos(latDiffRad) + gcZ * math.sin(latDiffRad);
    final geodeticY = gcY;
    final geodeticZ = -gcX * math.sin(latDiffRad) + gcZ * math.cos(latDiffRad);

    final h = math.sqrt(geodeticX * geodeticX + geodeticY * geodeticY);
    final f = math.sqrt(h * h + geodeticZ * geodeticZ);
    final inclinationDeg = math.atan2(geodeticZ, h) * (180.0 / math.pi);
    final declinationDeg = math.atan2(geodeticY, geodeticX) * (180.0 / math.pi);

    return GeomagneticFieldResult(
      x: geodeticX,
      y: geodeticY,
      z: geodeticZ,
      h: h,
      f: f,
      inclinationDeg: inclinationDeg,
      declinationDeg: declinationDeg,
    );
  }

  /// Calculates magnetic declination in degrees at [latitude] and [longitude]
  /// using the degree-12 spherical harmonic expansion of the World Magnetic Model 2025 (WMM2025).
  ///
  /// - Positive (+) indicates East declination (Magnetic North is East of True North).
  /// - Negative (-) indicates West declination (Magnetic North is West of True North).
  /// - [altitudeMeters] is height above the WGS-84 ellipsoid in meters (default 0.0).
  /// - [date] is the observation epoch (defaults to [DateTime.now]).
  static double getDeclination(
    double latitude,
    double longitude, {
    double altitudeMeters = 0.0,
    DateTime? date,
  }) {
    return getField(
      latitude,
      longitude,
      altitudeMeters: altitudeMeters,
      date: date,
    ).declinationDeg;
  }

  static _GeocentricCoordinates _computeGeocentricCoordinates(
    double gdLatitudeDeg,
    double gdLongitudeDeg,
    double altitudeMeters,
  ) {
    final altitudeKm = altitudeMeters / 1000.0;
    const a2 = _earthSemiMajorAxisKm * _earthSemiMajorAxisKm;
    const b2 = _earthSemiMinorAxisKm * _earthSemiMinorAxisKm;
    final gdLatRad = gdLatitudeDeg * (math.pi / 180.0);
    final clat = math.cos(gdLatRad);
    final slat = math.sin(gdLatRad);
    final tlat = slat / clat;
    final latRad = math.sqrt(a2 * clat * clat + b2 * slat * slat);

    final gcLatitudeRad =
        math.atan(tlat * (latRad * altitudeKm + b2) / (latRad * altitudeKm + a2));
    final gcLongitudeRad = gdLongitudeDeg * (math.pi / 180.0);

    final radSq = altitudeKm * altitudeKm +
        2 * altitudeKm * math.sqrt(a2 * clat * clat + b2 * slat * slat) +
        (a2 * a2 * clat * clat + b2 * b2 * slat * slat) /
            (a2 * clat * clat + b2 * slat * slat);
    final gcRadiusKm = math.sqrt(radSq);

    return _GeocentricCoordinates(
      latitudeRad: gcLatitudeRad,
      longitudeRad: gcLongitudeRad,
      radiusKm: gcRadiusKm,
    );
  }

  static final List<List<double>> _schmidtQuasiNormFactors =
      _computeSchmidtQuasiNormFactors(13);

  static List<List<double>> _computeSchmidtQuasiNormFactors(int maxN) {
    final factors = List<List<double>>.generate(
      maxN + 1,
      (n) => List<double>.filled(n + 1, 0.0),
    );
    factors[0][0] = 1.0;
    for (int n = 1; n <= maxN; n++) {
      factors[n][0] = factors[n - 1][0] * (2 * n - 1) / n;
      for (int m = 1; m <= n; m++) {
        factors[n][m] = factors[n][m - 1] *
            math.sqrt((n - m + 1) * (m == 1 ? 2 : 1) / (n + m));
      }
    }
    return factors;
  }

  // Official NOAA WMM-2025 Gauss Coefficients g(n, m) in nT (Epoch 2025.0)
  static const List<List<double>> _gCoeff = [
    [0.0],
    [-29351.8, -1410.8],
    [-2556.6, 2951.1, 1649.3],
    [1361.0, -2404.1, 1243.8, 453.6],
    [895.0, 799.5, 55.7, -281.1, 12.1],
    [-233.2, 368.9, 187.2, -138.7, -142.0, 20.9],
    [64.4, 63.8, 76.9, -115.7, -40.9, 14.9, -60.7],
    [79.5, -77.0, -8.8, 59.3, 15.8, 2.5, -11.1, 14.2],
    [23.2, 10.8, -17.5, 2.0, -21.7, 16.9, 15.0, -16.8, 0.9],
    [4.6, 7.8, 3.0, -0.2, -2.5, -13.1, 2.4, 8.6, -8.7, -12.9],
    [-1.3, -6.4, 0.2, 2.0, -1.0, -0.6, -0.9, 1.5, 0.9, -2.7, -3.9],
    [2.9, -1.5, -2.5, 2.4, -0.6, -0.1, -0.6, -0.1, 1.1, -1.0, -0.2, 2.6],
    [-2.0, -0.2, 0.3, 1.2, -1.3, 0.6, 0.6, 0.5, -0.1, -0.4, -0.2, -1.3, -0.7],
  ];

  // Official NOAA WMM-2025 Gauss Coefficients h(n, m) in nT (Epoch 2025.0)
  static const List<List<double>> _hCoeff = [
    [0.0],
    [0.0, 4545.4],
    [0.0, -3133.6, -815.1],
    [0.0, -56.6, 237.5, -549.5],
    [0.0, 278.6, -133.9, 212.0, -375.6],
    [0.0, 45.4, 220.2, -122.9, 43.0, 106.1],
    [0.0, -18.4, 16.8, 48.8, -59.8, 10.9, 72.7],
    [0.0, -48.9, -14.4, -1.0, 23.4, -7.4, -25.1, -2.3],
    [0.0, 7.1, -12.6, 11.4, -9.7, 12.7, 0.7, -5.2, 3.9],
    [0.0, -24.8, 12.2, 8.3, -3.3, -5.2, 7.2, -0.6, 0.8, 10.0],
    [0.0, 3.3, 0.0, 2.4, 5.3, -9.1, 0.4, -4.2, -3.8, 0.9, -9.1],
    [0.0, 0.0, 2.9, -0.6, 0.2, 0.5, -0.3, -1.2, -1.7, -2.9, -1.8, -2.3],
    [0.0, -1.3, 0.7, 1.0, -1.4, -0.0, 0.6, -0.1, 0.8, 0.1, -1.0, 0.1, 0.2],
  ];

  // Official NOAA WMM-2025 Secular Variation Rates deltaG(n, m) in nT/year
  static const List<List<double>> _deltaG = [
    [0.0],
    [12.0, 9.7],
    [-11.6, -5.2, -8.0],
    [-1.3, -4.2, 0.4, -15.6],
    [-1.6, -2.4, -6.0, 5.6, -7.0],
    [0.6, 1.4, 0.0, 0.6, 2.2, 0.9],
    [-0.2, -0.4, 0.9, 1.2, -0.9, 0.3, 0.9],
    [-0.0, -0.1, -0.1, 0.5, -0.1, -0.8, -0.8, 0.8],
    [-0.1, 0.2, 0.0, 0.5, -0.1, 0.3, 0.2, -0.0, 0.2],
    [-0.0, -0.1, 0.1, 0.3, -0.3, 0.0, 0.3, -0.1, 0.1, -0.1],
    [0.1, 0.0, 0.1, 0.1, -0.0, -0.3, 0.0, -0.1, -0.1, -0.0, -0.0],
    [0.0, -0.0, 0.0, 0.0, 0.0, -0.1, 0.0, -0.0, -0.1, -0.1, -0.1, -0.1],
    [0.0, 0.0, -0.0, -0.0, -0.0, -0.0, 0.1, -0.0, 0.0, 0.0, -0.1, -0.0, -0.1],
  ];

  // Official NOAA WMM-2025 Secular Variation Rates deltaH(n, m) in nT/year
  static const List<List<double>> _deltaH = [
    [0.0],
    [0.0, -21.5],
    [0.0, -27.7, -12.1],
    [0.0, 4.0, -0.3, -4.1],
    [0.0, -1.1, 4.1, 1.6, -4.4],
    [0.0, -0.5, 2.2, 0.4, 1.7, 1.9],
    [0.0, 0.3, -1.6, -0.4, 0.9, 0.7, 0.9],
    [0.0, 0.6, 0.5, -0.8, 0.0, -1.0, 0.6, -0.2],
    [0.0, -0.2, 0.5, -0.4, 0.4, -0.5, -0.6, 0.3, 0.2],
    [0.0, -0.3, 0.3, -0.3, 0.3, 0.2, -0.1, -0.2, 0.4, 0.1],
    [0.0, 0.0, -0.0, -0.2, 0.1, -0.1, 0.1, 0.0, -0.1, 0.2, -0.0],
    [0.0, -0.0, 0.1, -0.0, 0.1, -0.0, -0.0, 0.1, -0.0, 0.0, 0.0, 0.0],
    [0.0, -0.0, 0.0, -0.1, 0.1, -0.0, -0.0, -0.0, 0.0, -0.0, -0.0, 0.0, -0.1],
  ];
}

class _GeocentricCoordinates {
  const _GeocentricCoordinates({
    required this.latitudeRad,
    required this.longitudeRad,
    required this.radiusKm,
  });

  final double latitudeRad;
  final double longitudeRad;
  final double radiusKm;
}

class _WmmLegendreTable {
  _WmmLegendreTable(int maxN, double thetaRad)
      : p = List<List<double>>.generate(
          maxN + 1,
          (n) => List<double>.filled(n + 1, 0.0),
        ),
        pDeriv = List<List<double>>.generate(
          maxN + 1,
          (n) => List<double>.filled(n + 1, 0.0),
        ) {
    final cos = math.cos(thetaRad);
    final sin = math.sin(thetaRad);

    p[0][0] = 1.0;
    pDeriv[0][0] = 0.0;

    for (int n = 1; n <= maxN; n++) {
      for (int m = 0; m <= n; m++) {
        if (n == m) {
          p[n][m] = sin * p[n - 1][m - 1];
          pDeriv[n][m] = cos * p[n - 1][m - 1] + sin * pDeriv[n - 1][m - 1];
        } else if (n == 1 || m == n - 1) {
          p[n][m] = cos * p[n - 1][m];
          pDeriv[n][m] = -sin * p[n - 1][m] + cos * pDeriv[n - 1][m];
        } else {
          final k = ((n - 1) * (n - 1) - m * m) / ((2 * n - 1) * (2 * n - 3));
          p[n][m] = cos * p[n - 1][m] - k * p[n - 2][m];
          pDeriv[n][m] =
              -sin * p[n - 1][m] + cos * pDeriv[n - 1][m] - k * pDeriv[n - 2][m];
        }
      }
    }
  }

  final List<List<double>> p;
  final List<List<double>> pDeriv;
}
