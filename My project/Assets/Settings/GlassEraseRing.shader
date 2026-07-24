Shader "Custom/GlassEraseRing"
{
    Properties
    {
        [HDR]
        _MainColor("Main Color", Color) = (1,1,1,1)

        _AngleMask("Angle Mask", 2D) = "black" {}

        _CircleRadius("Circle Radius", Float) = 0.6
        _CircleWidth("Circle Width", Float) = 0.4
        _EdgeBlur("Edge Blur", Float) = 0.01
    }

    SubShader
    {
        Tags
        {
            "RenderType"="Transparent"
            "Queue"="Transparent"
            "RenderPipeline"="UniversalPipeline"
        }

        Blend SrcAlpha OneMinusSrcAlpha
        ZWrite Off
        Cull Off

        Pass
        {
            Name "GlassEraseRing"
            Tags
            {
                "LightMode"="UniversalForward"
            }

            HLSLPROGRAM

            #pragma vertex vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            struct Attributes
            {
                float4 positionOS : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct Varyings
            {
                float4 positionHCS : SV_POSITION;
                float2 uv : TEXCOORD0;
            };

            TEXTURE2D(_AngleMask);
            SAMPLER(sampler_AngleMask);

            CBUFFER_START(UnityPerMaterial)

                half4 _MainColor;

                float _CircleRadius;
                float _CircleWidth;
                float _EdgeBlur;

            CBUFFER_END

            Varyings vert(Attributes IN)
            {
                Varyings OUT;

                OUT.positionHCS =
                    TransformObjectToHClip(
                        IN.positionOS.xyz
                    );

                OUT.uv =
                    IN.uv;

                return OUT;
            }

            half4 frag(Varyings IN) : SV_Target
            {
                float2 uv =
                    IN.uv * 2.0 - 1.0;

                float dist =
                    length(uv);

                float halfWidth =
                    _CircleWidth * 0.5;

                float inner =
                    _CircleRadius - halfWidth;

                float outer =
                    _CircleRadius + halfWidth;

                float outerMask =
                    1.0 - smoothstep(
                        outer - _EdgeBlur,
                        outer + _EdgeBlur,
                        dist
                    );

                float innerMask =
                    smoothstep(
                        inner - _EdgeBlur,
                        inner + _EdgeBlur,
                        dist
                    );

                float ring =
                    outerMask * innerMask;

                float angle =
                    atan2(
                        uv.y,
                        uv.x
                    );

                if (angle < 0.0)
                {
                    angle += 6.2831853;
                }

                float angleUV =
                    angle / 6.2831853;

                float erased =
                    SAMPLE_TEXTURE2D(
                        _AngleMask,
                        sampler_AngleMask,
                        float2(angleUV, 0.5)
                    ).r;

                ring *= 1.0 - erased;

                half4 color =
                    _MainColor;

                //color.a *= ring;

                return color;
            }

            ENDHLSL
        }
    }
}