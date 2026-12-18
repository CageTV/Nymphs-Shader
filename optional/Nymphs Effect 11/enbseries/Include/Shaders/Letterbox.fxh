// Crop Assistant by Wolrajh 

#define Hratio 1
#define cropOffset 0

float4 PS_wolCropPreview(float4 position : SV_Position, VS_OUTPUT_POST IN) : SV_Target
{
	float4 res;
	if (ENABLE_CROPPREVIEW==true)	// Is the Crop Assistant even enabled ?
	{
	float fCropHeight = 0.0;	// defaulting
	float fCropOffsetH = 0.0;	// defaulting
	float fCropWidth = 0.0;		// defaulting	float fCropHeight = 0.0;	// defaulting
	float fCropOffsetW = 0.0;		// defaulting
		if (Wratio > Hratio && (Wratio/Hratio) > ScreenSize.z)								// Basically, detects if portrait or landscape, or if input aspect ratio leads to something narrower than current output aspect ratio
		{
			fCropOffsetH = cropOffset;
			fCropHeight=(1-(ScreenSize.z/Wratio)*Hratio)*0.5;								// Landscape
		} else {
			 fCropOffsetW = cropOffset;
			fCropWidth=((ScreenSize.z-(Wratio/Hratio))*0.5)/ScreenSize.z;			// Portrait
		}
	
		if (IN.txcoord0.y > 1.0f - fCropHeight + fCropOffsetH || IN.txcoord0.y  < fCropHeight  + fCropOffsetH|| IN.txcoord0.x > 1.0f - fCropWidth + fCropOffsetW || IN.txcoord0.x  < fCropWidth  + fCropOffsetW ) 		// Detects if pixel in border
		{
			res = float4(0.0f, 0.0f, 0.0f, 0.0f);																																											// Turns pixel Black...
		}	else {
			res.xyz = TextureColor.Sample(LinearSampler, IN.txcoord0.xy).rgb;																																// ... Or keeps it identical.
		}
		
	} else { 										// If Crop Assistant not enabled, keeps the pixel the way it was.
		res.xyz = TextureColor.Sample(LinearSampler, IN.txcoord0.xy).rgb;
	}
	
	res.w = 1.0;
	return res;
}