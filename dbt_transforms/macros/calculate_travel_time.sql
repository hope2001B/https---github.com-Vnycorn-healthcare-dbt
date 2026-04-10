{% macro calculate_travel_distance(lat1, lon1, lat2, lon2, unit='km') %}
{#
    Calculates the distance between two geographic coordinates using the Haversine formula.

    The Haversine formula determines the great-circle distance between two points on a sphere
    given their longitudes and latitudes. This is essential for:
    - Calculating patient travel distance to facilities
    - Care coordinator routing optimization
    - Facility search radius for patients
    - Service service_area management
    - Appointment travel time estimations

    Args:
        lat1: Latitude of the first point (origin) - column name or value
        lon1: Longitude of the first point (origin) - column name or value
        lat2: Latitude of the second point (destination) - column name or value
        lon2: Longitude of the second point (destination) - column name or value
        unit: Unit of measurement - 'km' (default), 'miles', or 'meters'

    Returns:
        Distance between the two points in the specified unit

    Formula:
        a = sin^2(dlat/2) + cos(lat1) * cos(lat2) * sin^2(dlon/2)
        c = 2 * atan2(sqrt(a), sqrt(1-a))
        d = R * c

        Where R is Earth's radius (6371 km / 3959 miles)

    Examples:
        {{ calculate_travel_distance('facility_lat', 'facility_lon', 'patient_lat', 'patient_lon') }}
        -- Returns distance in kilometers

        {{ calculate_travel_distance('patient_latitude', 'patient_longitude', 'facility_latitude', 'facility_longitude', 'miles') }}
        -- Returns distance in miles

    Usage in models:
        SELECT
            appointment_id,
            {{ calculate_travel_distance('facility_latitude', 'facility_longitude',
                                  'patient_latitude', 'patient_longitude') }} as patient_travel_distance_km,
            {{ calculate_travel_distance('coordinator_latitude', 'coordinator_longitude',
                                  'facility_latitude', 'facility_longitude', 'meters') }} as coordinator_to_facility_m
        FROM encounters
#}

    {%- set earth_radius_km = var('geo_settings', {}).get('earth_radius_km', 6371) -%}

    {%- if unit == 'miles' -%}
        {%- set radius = 3959 -%}
    {%- elif unit == 'meters' -%}
        {%- set radius = earth_radius_km * 1000 -%}
    {%- else -%}
        {%- set radius = earth_radius_km -%}
    {%- endif -%}

    (
        {{ radius }} * 2 * ASIN(
            SQRT(
                POWER(SIN((RADIANS({{ lat2 }}) - RADIANS({{ lat1 }})) / 2), 2) +
                COS(RADIANS({{ lat1 }})) * COS(RADIANS({{ lat2 }})) *
                POWER(SIN((RADIANS({{ lon2 }}) - RADIANS({{ lon1 }})) / 2), 2)
            )
        )
    )

{% endmacro %}


{% macro calculate_straight_line_distance(lat1, lon1, lat2, lon2) %}
{#
    Calculates approximate straight-line distance using the Equirectangular approximation.
    This is faster than Haversine but less accurate for long distances.
    Best used for short distances (< 100km) where speed is preferred over precision.

    In healthcare context, useful for:
    - Quick proximity checks for nearby facilities
    - Ambulance dispatch radius filtering
    - Home care visit service_area estimation

    Returns distance in kilometers.
#}

    {%- set earth_radius_km = var('geo_settings', {}).get('earth_radius_km', 6371) -%}

    (
        {{ earth_radius_km }} * SQRT(
            POWER(RADIANS({{ lat2 }}) - RADIANS({{ lat1 }}), 2) +
            POWER((RADIANS({{ lon2 }}) - RADIANS({{ lon1 }})) * COS(RADIANS(({{ lat1 }} + {{ lat2 }}) / 2)), 2)
        )
    )

{% endmacro %}


{% macro is_within_service_radius(lat1, lon1, lat2, lon2, radius_km) %}
{#
    Checks if a patient is within a facility's service radius.
    Useful for filtering eligible facilities, home care service_areas,
    or ambulance dispatch coverage areas.

    Returns: Boolean (true if within service radius, false otherwise)
#}

    ({{ calculate_travel_distance(lat1, lon1, lat2, lon2) }} <= {{ radius_km }})

{% endmacro %}

