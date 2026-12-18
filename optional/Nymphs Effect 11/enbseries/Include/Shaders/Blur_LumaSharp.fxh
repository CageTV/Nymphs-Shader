float4 enbBlur(float4 inColor, float2 inCoord)
{
if (ENABLE_BLURRING==false) return float4(TextureColor.Sample(PointSampler, inCoord.xy));

  float4 color;
  float4 centercolor;
  float2 pixeloffset = ScreenSize.y;
  pixeloffset.y     *= ScreenSize.z;

    centercolor = TextureColor.Sample(PointSampler, inCoord.xy);
    color       = 0.0;
    float2 offsets[4]=
    {
      float2(-1.0,-1.0),
      float2(-1.0, 1.0),
      float2( 1.0,-1.0),
      float2( 1.0, 1.0),
    };
    for (int i=0; i<4; i++)
    {
      float2 coord = offsets[i].xy * pixeloffset.xy * EBlurRange + inCoord.xy;
      color.xyz += TextureColor.Sample(LinearSampler, coord.xy);
    }
    color.xyz += centercolor.xyz;
    color.xyz *= 0.2;

    inColor.xyz = lerp(centercolor.xyz, color.xyz, EBlurAmount);

  return inColor;
}

float4 enbSharpen(float4 inColor, float2 inCoord)
{
if (ENABLE_SHARPENING==false) return float4(TextureColor.Sample(PointSampler, inCoord.xy));

  float4 color;
  float4 centercolor;
  float2 pixeloffset = ScreenSize.y;
  pixeloffset.y     *= ScreenSize.z;

/// Simple depth implementation
  float Depth = TextureDepth.Sample(PointSampler, inCoord.xy ).x;
  float linDepthFromS = linearDepth(Depth, 0.5f, fSharpFDepth);

    centercolor = TextureColor.Sample(PointSampler, inCoord.xy);
    color       = 0.0;
    float2 offsets[4]=
    {
      float2(-1.0,-1.0),
      float2(-1.0, 1.0),
      float2( 1.0,-1.0),
      float2( 1.0, 1.0),
    };
    for (int i=0; i<4; i++)
    {
      float2 coord = offsets[i].xy * pixeloffset.xy * ESharpRange + inCoord.xy;
      color.xyz   += TextureColor.Sample(LinearSampler, coord.xy);
    }
    color.xyz *= 0.25;

    float diffgray = dot((centercolor.xyz - color.xyz), 0.3333);

/// Apply depth based sharpening
    if (ENABLE_DEPTHSHARP==true)  diffgray = diffgray * (1.0f - linDepthFromS);

/// Simply does not blend the pre-sharpening scene with the post-sharpening scene together,
/// not true conversion to and from and Luma sharpening.
	if (ENABLE_LUMA==false) {
		inColor.xyz = ESharpAmount * centercolor.xyz * diffgray + centercolor.xyz;
	} else {
        inColor.xyz = ESharpAmount * diffgray + centercolor.xyz;
    }

/*	if (VISUALIZE_SHARP==true && ENABLE_LUMA==false) {
		inColor.rgb = ESharpAmount * centercolor.xyz * diffgray;
	} else if (VISUALIZE_SHARP==true && ENABLE_LUMA==true) {
        inColor.rgb = ESharpAmount * diffgray;
    }
*/

  return inColor;
}


float4 PS_Blur(VS_OUTPUT_POST IN, float4 v0 : SV_Position0) : SV_Target
{
  float4 res;

    res = enbBlur(res, IN.txcoord0.xy);

  res.w = 1.0;
  return res;
}

float4 PS_Sharp(VS_OUTPUT_POST IN, float4 v0 : SV_Position0) : SV_Target
{
  float4 res;

    res = enbSharpen(res, IN.txcoord0.xy);

  res.w = 1.0;
  return res;
}