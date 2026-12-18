/**
  Fake Ray Tracing
  HELPER FILE - FUNCTIONS
  by Chris Michaelides ~ grVulture
 
  This shader uses a simple ray marching 
  technique to trace rays through the scene 
  and accumulate the color and distance along the ray.

  Keep in mind that this code is not a complete 
  ray tracing solution and would not provide the 
  same level of accuracy and realism as 
  hardware-accelerated ray tracing.

  The benefit is that this shader is not costly on 
  performance, but still produces a relative good
  ray tracing effect.

*/
/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// LICENSE
// ============
// Code is licensed under: Attribution-NoDerivatives 4.0 International
//
// You are free to:
// Share - copy and redistribute the material in any medium or format
// for any purpose, even commercially.
//
// The licensor cannot revoke these freedoms as long as you follow the license terms.
//
// Under the following terms:
// Attribution - You must give appropriate credit, provide a link to the license, and indicate if changes were made.
// You may do so in any reasonable manner, but not in any way that suggests the licensor endorses you or your use.
//
// NoDerivatives - If you remix, transform, or build upon the material, you may not distribute the modified material.
//
// No additional restrictions - You may not apply legal terms or technological measures that legally restrict others from doing anything the license permits.
//
// https://creativecommons.org/licenses/by-nd/4.0
//
// Have fun,
// Written by Chris Michaelides ~ grVulture
/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

float4x4 CreateViewMatrix(float3 pos, float3 target, float3 up)
{
    float3 zaxis = normalize(target - pos);
    float3 xaxis = normalize(cross(up, zaxis));
    float3 yaxis = cross(zaxis, xaxis);
    float3 trans = -mul(pos, float3x3(xaxis, yaxis, zaxis));
    
    float4x4 view_matrix = float4x4(
        float4(xaxis.x, yaxis.x, zaxis.x, 0.0f),
        float4(xaxis.y, yaxis.y, zaxis.y, 0.0f),
        float4(xaxis.z, yaxis.z, zaxis.z, 0.0f),
        float4(trans.x, trans.y, trans.z, 1.0f)
    );

    return view_matrix;
}

float4x4 GetProjectionMatrix()
{
    float aspect_ratio = ScreenSize.y / ScreenSize.x;
    float fov_y = radians(FOV);
    float y_scale = 1.0f / tan(fov_y / 2.0f);
    float x_scale = y_scale / aspect_ratio;

    float4x4 projection_matrix = float4x4(
        x_scale, 0.0f, 0.0f, 0.0f,
        0.0f, y_scale, 0.0f, 0.0f,
        0.0f, 0.0f, far_plane / (far_plane - near_plane), 1.0f,
        0.0f, 0.0f, (-far_plane * near_plane) / (far_plane - near_plane), 0.0f
    );

    return projection_matrix;
}

float2 GetProjection(float3 position)
{
    float4 pos = float4(position, 1.0);
    pos = mul(pos, GetProjectionMatrix());
    pos /= pos.w;
    float2 screenPos = float2(pos.x, pos.y);
    screenPos = screenPos * 0.5f + 0.5f;
    screenPos.y = 1.0f - screenPos.y;
    screenPos *= float2(ScreenSize.x / ScreenSize.y, 1);
    return screenPos;
}

float4 IntersectBox(float3 rayOrigin, float3 rayDirection, float3 boxMin, float3 boxMax, float t)
{
    float tmin = (boxMin - rayOrigin) / rayDirection;
    float tmax = (boxMax - rayOrigin) / rayDirection;

    float3 realMin = min(boxMin, boxMax);
    float3 realMax = max(boxMin, boxMax);

    float3 t1 = min(tmin, tmax);
    float3 t2 = max(tmin, tmax);

    float tnear = max(max(t1.x, t1.y), t1.z);
    float tfar = min(min(t2.x, t2.y), t2.z);

    float4 result;
    result.w = 0; // set intersection to false by default

    if (tnear > 0 && tnear <= tfar)
    {
        result.x = tnear; // set t value to intersection point
        float3 intersectionPoint = rayOrigin + rayDirection * tnear;

        // Calculate the normal vector of the intersected plane
        float3 normal = 0;
        if (abs(intersectionPoint.x - realMin.x) < 0.001) normal = -float3(1, 0, 0);
        if (abs(intersectionPoint.x - realMax.x) < 0.001) normal = float3(1, 0, 0);
        if (abs(intersectionPoint.y - realMin.y) < 0.001) normal = -float3(0, 1, 0);
        if (abs(intersectionPoint.y - realMax.y) < 0.001) normal = float3(0, 1, 0);
        if (abs(intersectionPoint.z - realMin.z) < 0.001) normal = -float3(0, 0, 1);
        if (abs(intersectionPoint.z - realMax.z) < 0.001) normal = float3(0, 0, 1);
        result.yzw = normal; // set normal value to result vector
        result.w = 1; // set intersection to true
    }

    // The function returns a float4 where result.x contains the t value, 
    // result.yzw contains the normal vector, 
    // and result.w is a boolean value indicating whether an intersection occurred or not.
    return result;
}

float3 CalculateSurfaceColor(float3 hitPoint, float3 surfaceNormal, float3 viewDirection)
{
    float3 ambientColor = float3(0.1f, 0.1f, 0.1f); // set ambient color to 10% intensity
    float3 diffuseColor = float3(1.0f, 1.0f, 1.0f); // set diffuse color to white
    float3 specularColor = float3(1.0f, 1.0f, 1.0f); // set specular color to white
    float shininess = 50.0f; // set shininess to 50

    // Calculate diffuse light
    float3 lightDirection = -viewDirection;
    float diffuseIntensity = max(0.0f, dot(lightDirection, surfaceNormal));
    float3 diffuseLight = diffuseIntensity * diffuseColor;

    // Calculate specular light
    float3 reflectionDirection = reflect(-lightDirection, surfaceNormal);
    float specularIntensity = pow(max(0.0f, dot(reflectionDirection, viewDirection)), shininess);
    float3 specularLight = specularIntensity * specularColor;

    return ambientColor + diffuseLight + specularLight;
}

float CalculateSurfaceAlpha(float3 surfacePoint, float3 surfaceNormal, float3 viewDirection, float surfaceAlpha)
{
    float3 diffuseColor = float3(1.0f, 1.0f, 1.0f); // set diffuse color to white
    float3 specularColor = float3(1.0f, 1.0f, 1.0f); // set specular color to white
    float shininess = 50.0f; // set shininess to 50

    float3 lightDirection = normalize(-viewDirection);

    float diffuseFactor = dot(surfaceNormal, -lightDirection);
    float specularFactor = pow(max(0, dot(reflect(-lightDirection, surfaceNormal), -viewDirection)), shininess);

    float diffuse = max(0, diffuseFactor * diffuseColor);
    float specular = max(0, specularFactor * specularColor);

    float alpha = (diffuse + specular) * surfaceAlpha;

    return alpha;
}

float4 CalculateSurfaceColorAndAlpha(float3 surfacePoint, float3 surfaceNormal, float3 viewDirection, float alpha)
{
    // Compute the surface color
    float3 surfaceColor = CalculateSurfaceColor(surfacePoint, surfaceNormal, viewDirection);

    // Compute the surface alpha
    float surfaceAlpha = CalculateSurfaceAlpha(surfacePoint, surfaceNormal, viewDirection, alpha);

    // Return the surface color and alpha as a float4
    return float4(surfaceColor, surfaceAlpha);
}

float GetReflectivity(float3 albedo, float metallic, float roughness, float3 viewDirection, float3 normal, float3 lightDirection)
{
    // Calculate the dielectric specular reflectance using Schlick's approximation
    float F0 = 0.04; // Set the base reflectance to a typical value of 4%
    float3 F0Color = lerp(float3(F0, F0, F0), albedo, metallic); // Adjust the reflectance based on the material's metallic value
    float Fd = 1.0 - metallic; // Calculate the diffuse reflectance based on the material's metallic value
    float3 FdColor = albedo * Fd;

    float PI_float = 3.141592;

    // Calculate the specular reflectance using the GGX microfacet model
    float alpha = roughness * roughness;
    float a2 = alpha * alpha;
    float NdotV = abs(dot(normalize(viewDirection), normal));
    float NdotL = abs(dot(normalize(lightDirection), normal));
    float3 half = normalize(lightDirection + viewDirection);
    float NdotH = abs(dot(normal, half));
    float D = a2 / (PI_float * pow(NdotH * NdotH * (a2 - 1.0) + 1.0, 2.0));
    float G = min(1.0, min(2.0 * NdotH * NdotV / dot(half, viewDirection), 2.0 * NdotH * NdotL / dot(half, lightDirection)));
    float3 F = F0Color + (float3(1.0, 1.0, 1.0) - F0Color) * pow(1.0 - NdotL, 5.0);
    float3 specular = F * G * D / (4.0 * NdotL * NdotV);

    // Calculate the total reflectivity
    float3 diffuse = FdColor / PI_float;
    float3 reflectivityColor = lerp(diffuse, specular, metallic);
    float reflectivity = dot(reflectivityColor, float3(0.299, 0.587, 0.114)); // Convert to grayscale using sRGB luminance

    return reflectivity;
}

float4 BackgroundColor(float3 direction)
{
    // Compute the sky color using a simple gradient
    float t = (direction.y + 1.0) * 0.5;
    return lerp(float4(1.0, 1.0, 1.0, 1.0), float4(0.5, 0.7, 1.0, 1.0), t);
}

float4 TraceRayFinal(float3 rayOrigin, float3 rayDirection, int maxDepth, float alpha, float3 cellMin, float3 cellMax)
{
    float4 color = BackgroundColor(rayDirection);
    float3 currentRayOrigin = rayOrigin;
    float3 currentRayDirection = rayDirection;
    float3 stack[10];
    int stackIndex = 0;

    for (int i = 0; i < maxDepth; i++)
    {
        // Compute the intersection point and surface normal
        float t = 0;
        float3 normal = float3(0, 0, 0);
        float4 intersect = IntersectBox(currentRayOrigin, currentRayDirection, cellMin, cellMax, t);

        // If the ray did not hit anything, return the background color
        if (intersect.w == false)
        {
            if (stackIndex == 0)
            {
                return color;
            }
            else
            {
                currentRayOrigin = stack[stackIndex - 1];
                currentRayDirection = stack[stackIndex];
                stackIndex -= 2;
                continue;
            }
        }

        t = intersect.x;
        normal = normalize(intersect.yzw);

        // Compute the surface color and alpha
        float4 surfaceColor = CalculateSurfaceColorAndAlpha(currentRayOrigin, normal, currentRayDirection, alpha);

        // Apply alpha blending
        color = alpha * surfaceColor + (1.0 - alpha) * color;

        // Compute the reflected and refracted rays
        float refractiveIndex = 1.0;
        float3 reflectedRayDirection = reflect(currentRayDirection, normal);
        float3 refractedRayDirection = refract(currentRayDirection, normal, refractiveIndex);

        // Push the reflected and refracted rays onto the stack
        stack[stackIndex] = intersect.xyz + reflectedRayDirection * 0.001;
        stack[stackIndex + 1] = reflectedRayDirection;
        stackIndex += 2;

        stack[stackIndex] = intersect.xyz + refractedRayDirection * 0.001;
        stack[stackIndex + 1] = refractedRayDirection;
        stackIndex += 2;

        // Update the current ray direction and origin
        currentRayDirection = reflectedRayDirection;
        currentRayOrigin = intersect.xyz + currentRayDirection * 0.001;
    }

    return color;
}

float4 TraceRay(float3 rayOrigin, float3 rayDirection, int depth, float alpha)
{
    if (depth == 0)
    {
        return BackgroundColor(rayDirection);
    }
    float reflectionDepth = depth;

    // Define the grid properties
    float3 gridSize = float3(10, 10, 10); // size of the grid in world space
    float3 cellSize = float3(1, 1, 1); // size of each cell in world space
    int3 gridResolution = int3(gridSize / cellSize); // number of cells in each axis

    // Initialize viewDirection and lightDirection
    float3 viewDirection = normalize(-rayDirection);
    float3 lightDirection = normalize(-viewDirection);

    // Iterate through each cell of the grid
    float t = 0;
    float3 normal = float3(0, 0, 0);
    float3 surfaceColor = float3(0, 0, 0);
    float surfaceAlpha = 0;
    float3 reflectionColor = float3(0, 0, 0);
    float reflectionAlpha = 1.0f;
    int numReflections = 0;

    float3 cellPosition = float3(0, 0, 0);
    float3 cellMin = float3(0, 0, 0);
    float3 cellMax = float3(0, 0, 0);

    // Refractive index of air = 1.0, Refractive index of water = 1.33, and Refractive index of glass = 1.5.
    //
    // The computation required for volumetric ray tracing can be quite expensive, especially for scenes with many volumetric objects or high levels of scattering.
    // Because of this, we'll use a single, global refractive index value for the entire scene, 
    // rather than calculating the refractive index based on the specific media that the ray is passing through. 
    // This approach can simplify the code and allow for faster rendering
    float refractiveIndex = 1.0;

    for (int z = 0; z < gridResolution.z; z++)
    {
        for (int y = 0; y < gridResolution.y; y++)
        {
            for (int x = 0; x < gridResolution.x; x++)
            {
                // Compute the position and bounds of the current cell
                cellPosition = float3(x, y, z) * cellSize;
                cellMin = cellPosition - cellSize / 2;
                cellMax = cellPosition + cellSize / 2;

                // Check if the ray intersects with the cell
                float4 intersect = IntersectBox(rayOrigin, rayDirection, cellMin, cellMax, t);
                if (intersect.w == true)
                {
                    t = intersect.x;

                    // Calculate the surface color and alpha
                    float4 surface = CalculateSurfaceColorAndAlpha(rayOrigin + rayDirection * t, normal, viewDirection, alpha);
                    surfaceColor = surface.rgb;
                    surfaceAlpha = surface.a;

                    normal = normalize(intersect.yzw);

                    // Get material properties
                    float a = 1.0;
                    float b = 0.0; // 'a' and 'b' are constants that can be used to adjust the mapping function to the desired range of roughness values.
                    float roughness = sqrt(min(1, 1 - surface.a)) * a + b;
                    float metallic = (surface.r + surface.g + surface.b) / 3;

                    // Compute reflectivity parameter using PBR equation
                    float reflectivity = GetReflectivity(surface.rgb, metallic, roughness, viewDirection, normal, lightDirection);
                    //reflectivity = normalize(reflectivity);

                   // Check if the surface is reflective
                    if (reflectivity > 0 && numReflections < maxReflections)
                    {
                        // Estimate the reflection coefficient using the Fresnel equations
                        float n1 = 1.0f; // refractive index of air (or vacuum)
                        float n2 = surface.a; // refractive index of the material
                        float3 incidentDirection = -rayDirection;
                        float cosI = dot(normal, incidentDirection);
                        float sinT2 = n1 / n2 * n1 / n2 * (1.0f - cosI * cosI);
                        float cosT = sqrt(1.0f - sinT2);
                        float rOrtho = (n2 * cosI - n1 * cosT) / (n2 * cosI + n1 * cosT);
                        float rParallel = (n1 * cosI - n2 * cosT) / (n1 * cosI + n2 * cosT);
                        float R = 0.5f * (rOrtho * rOrtho + rParallel * rParallel);

                        // Calculate the reflection direction;
                        float3 reflectionDirection = reflect(rayDirection, normal);

                        // This line multiplies the current reflection alpha by the reflection coefficient R, 
                        // effectively reducing the amount of light that is transmitted through the surface 
                        // and increasing the amount of light that is reflected. This is in line with the Fresnel equations, 
                        // which predict that the amount of reflected light increases as the angle of incidence approaches 90 degrees.
                        reflectionAlpha *= R;

                        reflectionDepth--;
                        if (reflectionDepth > 0) {
                            float4 reflectionColor = TraceRayFinal(rayOrigin + rayDirection * t, reflectionDirection, reflectionDepth, reflectionAlpha, cellMin, cellMax);
                            
                            surfaceColor = surfaceColor * (1.0f - reflectionAlpha) + reflectionColor.rgb * reflectionAlpha;
                            surfaceAlpha = surfaceAlpha * (1.0f - reflectionAlpha) + reflectionColor.a * reflectionAlpha;
                        }

                        numReflections++;
                    }

                    // Exit the loop if we hit something
                    return normalize(float4(surfaceColor, surfaceAlpha));
                }
            }
        }
    }

    // Return the background color if the ray did not hit anything
    return BackgroundColor(rayDirection);
}

// Calculate the color gradient at the given texture coordinates
float3 calculateColorGradient(float3 color1, float3 color2)
{
    float3 gradient = abs(color1 - color2);
    return gradient;
}

// Calculate the length of the gradient at the given texture coordinates
float gradientLength(float3 gradient)
{
    return sqrt(dot(gradient, gradient));
}

float CalculateColorVariance(float3 sceneColor, float3 neighborColor)
{
    float3 dX = ddx(sceneColor);
    float3 dY = ddy(sceneColor);
    float2 screenSpaceDerivatives1 = float2(length(dX), length(dY));

    dX = ddx(neighborColor);
    dY = ddy(neighborColor);
    float2 screenSpaceDerivatives2 = float2(length(dX), length(dY));

    float2 variances = dot(screenSpaceDerivatives1, screenSpaceDerivatives2);

    float variance = dot(variances, variances);

    return variance;
}

float4 getColor(float4 position : SV_Position0, float2 texcoord : TEXCOORD0) : SV_TARGET
{
    float4 color = TextureColor.Sample(RT_ColorSampler, texcoord);
    return color;
}

