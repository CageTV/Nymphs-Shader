/**
  Fake Ray Tracing
  MAIN FILE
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

//=================================================================================================================
//  DATA STRUCTURE
//=================================================================================================================

struct VS_OUTPUT_POST_RT
{
  float4 vpos : SV_POSITION;
  float2 txcoord : TEXCOORD0;
};

struct VS_INPUT_POST_RT
{
  float3 pos : SV_POSITION;
  float2 txcoord : TEXCOORD0;
};

VS_OUTPUT_POST_RT VS_PostProcess_RT (VS_INPUT_POST_RT IN)
{
  VS_OUTPUT_POST_RT OUT;

  float4 pos = float4 (IN.pos.x, IN.pos.y, IN.pos.z, 1.0);

  OUT.vpos = pos;
  OUT.txcoord.xy = IN.txcoord.xy;

  return OUT;
}

//==============//
// COLOR SAMPLE //
//==============//
SamplerState RT_ColorSampler
{
    Filter = MIN_MAG_MIP_POINT;
    AddressU = Clamp;
    AddressV = Clamp;
};

//==============//
// SEMANTICS    //
//==============//
// Declare the depth input semantic
float depth : SV_Depth;

//==============//
// HELPERS      //
//==============//
#include "Include/Shaders/FakeRT_Functions.fxh"

//==============//
// RAY TRACING  //
//==============//
float4 RayTracingShader(float4 position : SV_Position0, float2 texcoord : TEXCOORD0) : SV_TARGET
{
    float4 sceneColor = TextureColor.Sample(RT_ColorSampler, texcoord);
    float luminance = dot(sceneColor.rgb, float3(0.299, 0.587, 0.114)); // calculate luminance
    float neighborLuminance = luminance;

    if (RTEnable && luminance > colorthreshold) // check if pixel is not in the shadows...
    {
        float4x4 view_matrix = CreateViewMatrix(float3(0, 0, 0), float3(0, 0, -1), float3(0, 1, 0));
        float4x4 viewProj = mul(view_matrix, GetProjectionMatrix());

        // Convert pixel coordinates to screen coordinates
        float4 pixelPos = float4(texcoord.xy * 2.0f - 1.0f, 0.0f, 1.0f);
        
        // Get the camera position
        float4 clip_space_pos = float4(pixelPos.xy, 0.0f, 1.0f);
        float4 view_space_pos = mul(clip_space_pos, transpose(viewProj)); // inverse the matrix
        if (view_space_pos.w==0)
        {
            view_space_pos.w = 1.0f;
        }
        float3 camera_pos = view_space_pos.xyz / view_space_pos.w;

        // Transform pixel position from screen space to view space
        float4 viewPos = mul(pixelPos, transpose(viewProj));
        viewPos.z = 1.0f;
        
        // Transform view position to world position
        float4 worldPos = mul(viewPos, transpose(view_matrix));
        
        // Compute ray direction in world space
        float3 rayDir = normalize(worldPos.xyz - camera_pos);
        
        // Retrieve the depth value
        float sceneDepth = depth;
        //float accumulatedAlpha = sceneColor.a; // get the alpha value of the current pixel. NOT NEEDED ANYMORE
        
        // Do ray tracing here...
        float2 tempcoord = texcoord;
        float3 accumulatedColor = 0;
        float3 currentPos = camera_pos;
        float4 neighborColor = sceneColor;
        float3 colorGradient = float3(0.0f, 0.0f, 0.0f);
        float totalLight = 1;
        float colorDifference = 0.0;
        float distance = 0.0;
        float step = stepSize * 0.001;
        for (int i = 0; i < maxSteps; i++)
        {
            // Compute the distance to the current pixel
            distance = length(currentPos - camera_pos);
            if (distance > sceneDepth)
            {
                break;
            }
            
            sceneColor = TraceRay(currentPos, rayDir, depthUI, sceneColor.a);
            luminance = dot(sceneColor.rgb, float3(0.299, 0.587, 0.114)); // calculate luminance

            // Accumulate the light
            accumulatedColor += sceneColor.rgb * step;
            totalLight *= sceneColor.a;
            //totalLight += sceneColor.rgb;
            
            // Exit loop if no more light is being received
            if (totalLight <= 0.0) {
                break;
            }

            // Evaluate the color difference with neighboring pixels
            neighborColor = TraceRay(currentPos + (rayDir * step), rayDir, depthUI, sceneColor.a);
            //colorDifference = CalculateColorVariance(sceneColor.rgb, neighborColor); ABANDONED. Let's try something else...
            neighborLuminance = dot(neighborColor.rgb, float3(0.299, 0.587, 0.114)); // calculate luminance
            colorDifference = abs(luminance - neighborLuminance);

            // Now what we want to do is provide finer quality ray tracing the more complex the scene is.
            // So, in the case colorDifference is higher than the threshold we've set, reduce the ray tracing step by half, for finer quality.
            if (colorDifference > colorthreshold)
            {
                // Reduce the step size
                step *= 0.5;
            }
            else
            {
                // Stop the loop if the color difference is below the threshold
                break;
            }

            // Move the current position forward along the ray
            currentPos += rayDir * step;
        }
        
        // Multiply the total light by the final step size to obtain the accumulated color. DONE IN THE LOOP
        //float3 accumulatedColor = totalLight * step;

        // Return the final pixel color    
        return float4(accumulatedColor, sceneColor.a); // chatGPT said I should use the alpha value of the last hit point. I still don't get why, but let's try it... Forget about: , accumulatedAlpha);

    }

    return sceneColor; // pixel is in the shadows; return as is
}

//==============//
// Pixel Shader //
//==============//
float4 PS_RayTracingShader(VS_OUTPUT_POST_RT IN, float4 v0 : SV_Position0) : SV_Target
{
  float4 color = getColor(v0, IN.txcoord.xy);
  float4 accumulatedColor = RayTracingShader(v0, IN.txcoord.xy);
  float4 blendedColor = accumulatedColor + (1.0 - accumulatedColor.a) * color;

    if (alphaEnable)
    {
        blendedColor.a = alphaUI;
    }

    if (RTEnable)
    {
        return float4(blendedColor.rgb / blendedColor.a, blendedColor.a);
    }

    return color;
}

//============//
// Techniques //
//============//
// Add this to your enbeffectpostpass techniques...
// Check ENB documentation about how to add to your postpass techniques without errors...
///-----------------------------------------------------------------------------
/*
technique11 myTechnique  /// RayTracing
{
  pass RayTracing
  {
    SetVertexShader(CompileShader(vs_5_0, VS_PostProcess_RT()));
    SetPixelShader(CompileShader(ps_5_0, PS_RayTracingShader()));
  }
}
*/
