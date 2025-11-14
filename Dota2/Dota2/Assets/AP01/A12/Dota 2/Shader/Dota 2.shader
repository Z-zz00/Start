Shader "Z/Dota 2 Test"
{
    Properties
    {
        // 基础纹理和纹理属性控制
    	[Foldout(1, 1, 0, 1)]_PBR("纹理和属性_Foldout", Float) = 1
    	[Foldout(3, 2, 0, 1)]_Textures("纹理贴图_Foldout", Float) = 1
    	
		[NoScaleOffset][Tex(_BaseColor)]_BaseMap("基础色/透明通道", 2D) = "white" {}
		[HideInInspector]_BaseColor("基础色染色", Color) = (1,1,1,1)
        
		[NoScaleOffset][Tex(_BumpScale)]_BumpMap("法线", 2D) = "bump" {}
		[HideInInspector]_BumpScale("法线强度", Range( 0 , 2 )) = 1
        
		[NoScaleOffset][Tex]_SpecularMap("镜面反射贴图", 2D) = "white" {}
    	
    	[NoScaleOffset][Tex(_MetallicInt)]_MetallicMap("金属度遮罩", 2D) = "black" {}
		[HideInInspector]_MetallicInt("金属度遮罩强度", Range( 0 , 1 )) = 1
        
    	[NoScaleOffset][Tex(_EmissionColor)]_EmissionMap("发光度遮罩", 2D) = "black" {}
		[HideInInspector][HDR]_EmissionColor("发光度染色", Color) = (1,1,1)
    	
    	[NoScaleOffset][Tex(_CubeMapInt)]_CubeMap("环境球", Cube) = "_skybox" {}
    	[HideInInspector]_CubeMapInt("环境球亮度", Range( 0 , 100 )) = 1
    	
    	[NoScaleOffset][Tex]_FresnelWarp("菲涅尔映射", 2D) = "gray" {}
    	
    	[Tex(_DiffuseWarpInt)]_DiffuseWarp("光照颜色映射", 2D) = "gray" {}
    	[HideInInspector]_DiffuseWarpInt("颜色映射强度", Range( 0 , 1 )) = 1
    	
    	[Foldout(3, 1, 0, 1)]_Properties("属性控制_Foldout", Float) = 1
    	
    	[Foldout(4, 3, 0, 0)]_Specular("镜面反射属性_Foldout", Float) = 1
    	
		_SpecularInt("镜面反射强度", Range( 0 , 1 )) = 1
    	_TintMaskInt("高光颜色混合度", Range( 0 , 1 )) = 1
    	[PowerSlider(2)]_SpecularPow("高光次幂", Range( 0 , 1 )) = 1
    	
    	[Foldout(4, 3, 0, 0)]_Fresnel("菲涅尔属性_Foldout", Float) = 1
    	
    	_fresnelCol("菲涅尔漫射强度", Range( 0 , 1 )) = 1
    	_fresnelSpec("菲涅尔镜面反射强度", Range( 0 , 10 )) = 1
        _fresnelRim("菲涅尔边缘光强度", Range( 0 , 10 )) = 1
    	
    	[Foldout(4, 3, 0, 0)]_Rim("边缘光属性_Foldout", Float) = 1
    	
    	[HDR]_fresnelRimColor("边缘光颜色", Color) = (1,1,1)
    	_RimInt("边缘光强度", Range( 0 , 10 )) = 1
    	
    	[Foldout(1, 1, 0, 0)]_Other("其他_Foldout", Float) = 1
    	
    	[HideInInspector]_cutoff("透明度裁剪阈值", Range( 0 , 1 )) = 0.5
        
    }
    SubShader
    {
        Tags { "RenderType" = "Opaque" "RenderPipeline" = "UniversalPipeline" "Queue" = "Geometry" }
        LOD 100
        
        HLSLINCLUDE
			// 头文件
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
		#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Shadows.hlsl"
        
        
        CBUFFER_START(UnityPerMaterial)
        
			// 基础纹理和纹理属性控制
        
            half4 _BaseMap_ST;
            half4 _BaseColor;
            
            half4 _BumpMap_ST;
            half  _BumpScale;
        
            half4 _SpecularMap_ST;
            half  _SpecularInt;
			half  _RimInt;
			half  _TintMaskInt;
			half  _SpecularPow;

			half4 _MetallicMap_ST;
            half  _MetallicInt;
        
            half4 _EmissionMap_ST;
            half4 _EmissionColor;

			half4 _CubeMap_ST;
    		half  _CubeMapInt;
    		
	        half4 _DiffuseWarp_ST;
    		half  _DiffuseWarpInt;
    		
    		half4 _FresnelWarp_ST;
    		half  _fresnelCol;
	        half  _fresnelRim;
	        half  _fresnelSpec;
			half3 _fresnelRimColor;

			half  _cutoff;
			half  _color;
        
        CBUFFER_END
			
                    // 声明2D纹理和采样器
            TEXTURE2D(_BaseMap);			SAMPLER(sampler_BaseMap);
            TEXTURE2D(_BumpMap);			SAMPLER(sampler_BumpMap);
            TEXTURE2D(_MetallicMap);		SAMPLER(sampler_MetallicMap);
            TEXTURE2D(_SpecularMap);		SAMPLER(sampler_SpecularMap);
            TEXTURE2D(_EmissionMap);		SAMPLER(sampler_EmissionMap);
            TEXTURE2D(_DiffuseWarp);		SAMPLER(sampler_DiffuseWarp);
            TEXTURE2D(_FresnelWarp);		SAMPLER(sampler_FresnelWarp);
            
            TEXTURECUBE(_CubeMap);			SAMPLER(sampler_CubeMap);
			
        ENDHLSL
        
        Pass
        {
            Name "ForwardLit"
            Tags { "LightMode" = "UniversalForward" }
            Cull Off
            
            HLSLPROGRAM
            
            #pragma vertex vert
            #pragma fragment frag
            
            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS
			#pragma multi_compile _ _MAIN_LIGHT_SHADOWS_CASCADE
			#pragma multi_compile _ _SHADOWS_SOFT
            
            struct appdata
            {
                float4 vertex: POSITION;
                float2 uv: TEXCOORD0;
                float3 normalOS: NORMAL;                // 模型空间法线
                float4 tangentOS: TANGENT;              // 模型空间切线
            };
            
            struct v2f
            {
                float4 vertex: SV_POSITION;
                float2 uv: TEXCOORD0;
                float3 normalWS : TEXCOORD1;            // 世界空间法线
                float3 tangentWS : TEXCOORD2;           // 世界空间切线
                float3 bitangentWS : TEXCOORD3;         // 世界空间副切线
                float3 vertexWS : TEXCOORD4;            // 世界空间顶点位置
                float4 screenpos : TEXCOORD5;           // 屏幕空间坐标
            };
            

            
            v2f vert(appdata v)
            {
                v2f o;
                
                VertexPositionInputs vertexPos = GetVertexPositionInputs(v.vertex.xyz);
                o.vertex = vertexPos.positionCS;
                o.uv = TRANSFORM_TEX(v.uv, _EmissionMap);
                
                VertexNormalInputs normalInputs = GetVertexNormalInputs(v.normalOS.xyz,v.tangentOS);
                
                o.normalWS		= normalInputs.normalWS;				//世界空间法线
                o.tangentWS		= normalInputs.tangentWS;				//世界空间切线
                o.bitangentWS	= normalInputs.bitangentWS;				//世界空间副切线
                o.screenpos		= ComputeScreenPos(o.vertex);			//屏幕空间坐标
                o.vertexWS		= vertexPos.positionWS;					//世界空间坐标
                
                return o;
            }
            
            half4 frag(v2f i): SV_Target
            {
            	// 光照信息
                float4	SHADOW_COORDS	= TransformWorldToShadowCoord(i.vertexWS);
                Light	main_light		= GetMainLight(SHADOW_COORDS);
            	half	shadow			= saturate(main_light.shadowAttenuation);
            	
                // 纹理采样
				half4	BaseMap			= SAMPLE_TEXTURE2D(_BaseMap, sampler_BaseMap, i.uv);
				half3	BumpMap			= UnpackNormalScale(SAMPLE_TEXTURE2D(_BumpMap, sampler_BumpMap, i.uv) , _BumpScale);
				half4	SpecularMap		= SAMPLE_TEXTURE2D(_SpecularMap, sampler_SpecularMap, i.uv);
				half	MetallicMap		= SAMPLE_TEXTURE2D(_MetallicMap, sampler_MetallicMap, i.uv).r;
            	half3	EmissionMap		= SAMPLE_TEXTURE2D(_EmissionMap, sampler_EmissionMap, i.uv).rgb;
            	
            	// 纹理处理
            	half3	albedo			= BaseMap.rgb * _BaseColor.rgb;
            	half	opacity			= BaseMap.a * _BaseColor.a;
                half3	normal			= BumpMap;
                half	specularInt		= SpecularMap.r * _SpecularInt;
            	half	rim				= lerp(0,SpecularMap.g , _RimInt);
            	half	TintMask		= lerp(1,SpecularMap.b , _TintMaskInt);
            	half	SpecularPow		= SpecularMap.a * _SpecularPow;
            	half	metallic		= MetallicMap.r * _MetallicInt;
                half3	emission		= EmissionMap * albedo.rgb * _EmissionColor.rgb;
            	
            	
            	// 向量
                half3   viewDirWS		= normalize(_WorldSpaceCameraPos.xyz - i.vertexWS.xyz);
            	
                half3   normalWS		= TransformTangentToWorld(normal,real3x3(i.tangentWS, i.bitangentWS, i.normalWS));
				half	flipFactor		= sign(dot(normalWS, viewDirWS));
						normalWS		= normalize(normalWS * flipFactor);
            	
            	//half3	halfDirWS		= normalize(main_light.direction + viewDirWS);			// 世界空间半程向量

            	// 环境反射球
            	half3	reflectDirWS	= reflect(-viewDirWS, normalWS); 
            	half3	CubeMap			= SAMPLE_TEXTURECUBE(_CubeMap, sampler_CubeMap, reflectDirWS).rgb * _CubeMapInt;
            	
                // 点乘
                half	NdotL			= saturate(dot(normalWS, main_light.direction));
            	// half	NDotH			= max(0, dot(normalWS, halfDirWS));
            	half	VDotR			= max(0, dot(viewDirWS, reflectDirWS));
            	half	NdotV			= dot(normalWS,viewDirWS);

				// 漫反射颜色
				half3	diffcol			= lerp(albedo,half3(0.0,0.0,0.0),metallic);
            	// 镜面反射颜色
            	half3	speccol			= lerp(albedo,half3(0.3,0.3,0.3),TintMask) * specularInt;
            	
            	// 光照映射
            	half3	DiffuseWarp		= SAMPLE_TEXTURE2D(_DiffuseWarp, sampler_DiffuseWarp, NdotL).rgb;
            	half3	diffuseWarp		= lerp(NdotL , DiffuseWarp , _DiffuseWarpInt);
            	
				// 菲涅尔
    			half3	FresnelWarp		= lerp(SAMPLE_TEXTURE2D(_FresnelWarp, sampler_FresnelWarp, NdotV).rgb,0,metallic);
            	//half	fresnelCol		= FresnelWarp.r * _fresnelCol;							// 无效
            	half	fresnelRim		= FresnelWarp.g * _fresnelRim;
            	half	fresnelSpec		= FresnelWarp.b * _fresnelSpec;
            	
            	// 镜面反射
            	half3 	specular		= max(pow(VDotR,lerp(0.1,128,SpecularPow)) * _SpecularPow * NdotL * shadow,fresnelSpec) * _SpecularInt * speccol;
				half3	Highlight		= specularInt * VDotR * pow(VDotR,lerp(0.1,128,SpecularPow)) * lerp(albedo,half3(0.3,0.3,0.3),TintMask);
            	
            	// 镜面环境反射
				half	envspecInt		= max(fresnelSpec,metallic) * specularInt;
            	half3	envspec			= speccol * CubeMap * envspecInt;
            	
            	// 光照模型
                half3	Ramp_light		= saturate(diffuseWarp);
                half3	mainLight		= Ramp_light * main_light.color * shadow + _GlossyEnvironmentColor.rgb + envspec;
            	
            	// 边缘光
            	half3	Rim				= fresnelRim * rim * _fresnelRimColor * max(0,normalWS.g) * Ramp_light * shadow;
            	
            	// 输出颜色
                half4	col				= half4 ((diffcol+speccol) * mainLight + emission + specular + Rim + Highlight,opacity);
            	clip(col.a - _cutoff);
            	
                return	col;
            }
            ENDHLSL        
    
        }
        Pass
        {
            Name "ShadowCaster"
            Tags { "LightMode" = "ShadowCaster" }

            ZWrite On				// 开启深度写入
            ZTest LEqual			// 深度测试模式（小于等于时通过）
            ColorMask 0				// 关闭颜色通道输出（不写入 RGB 和 Alpha）
            Cull Off				// 开启双面渲染阴影

            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            
            struct appdata
            {
                float4 positionOS : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct v2f
            {
                float4 positionHCS : SV_POSITION;
                float2 uv : TEXCOORD0;
            };

            v2f vert(appdata v)
            {
                v2f o;
                o.positionHCS = TransformObjectToHClip(v.positionOS.xyz);
                o.uv = TRANSFORM_TEX(v.uv, _EmissionMap);										// 与前向渲染通道一致
                return o;
            }

            half4 frag(v2f i) : SV_Target
            {
                half4	BaseMap		= SAMPLE_TEXTURE2D(_BaseMap, sampler_BaseMap, i.uv);		// 采样颜色贴图，获取透明通道
            	
                clip(BaseMap.a * _BaseColor.a - _cutoff);										
            	
                return 0;																		// ShadowCaster pass颜色无意义
            }
            ENDHLSL
        }
    }
	CustomEditor "Scarecrow.SimpleShaderGUI"
}
