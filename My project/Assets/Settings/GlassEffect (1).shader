Shader "Custom/GlassEraseRing"
{
    Properties
    {
        [HDR]
        _MainColor("Main Color", Color) = (1,1,1,1)

        [MainTexture]
        _MainTex("Main Tex", 2D) = "white" {}

        _AngleMask("Angle Mask", 2D) = "black" {}

        _CircleRadius("Circle Radius", Float) = 0.8
        _CircleWidth("Circle Width", Float) = 0.15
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

            TEXTURE2D(_MainTex);
            SAMPLER(sampler_MainTex);

            TEXTURE2D(_AngleMask);
            SAMPLER(sampler_AngleMask);

            CBUFFER_START(UnityPerMaterial)

                half4 _MainColor;
                float4 _MainTex_ST;

                float _CircleRadius;
                float _CircleWidth;

            CBUFFER_END

            Varyings vert(Attributes IN)
            {
                Varyings OUT;

                OUT.positionHCS =
                    TransformObjectToHClip(IN.positionOS.xyz);

                OUT.uv =
                    TRANSFORM_TEX(IN.uv, _MainTex);

                return OUT;
            }

            half4 frag(Varyings IN) : SV_Target
            {
                half4 color =
                    SAMPLE_TEXTURE2D(
                        _MainTex,
                        sampler_MainTex,
                        IN.uv
                    ) * _MainColor;

                // 中心基準UV
                float2 uv =
                    IN.uv * 2.0 - 1.0;

                // 中心からの距離
                float dist =
                    length(uv);

                // リングサイズ
                float inner =
                    _CircleRadius - (_CircleWidth * 0.5);

                float outer =
                    _CircleRadius + (_CircleWidth * 0.5);

                // 境界ぼかし
                float blur = 0.01;

                // 外側
                float outerMask =
                    smoothstep(
                        outer + blur,
                        outer - blur,
                        dist
                    );

                // 内側
                float innerMask =
                    smoothstep(
                        inner + blur,
                        inner - blur,
                        dist
                    );

                // リング生成
                float ring =
                    outerMask - innerMask;

                // 角度取得
                float angle =
                    atan2(uv.y, uv.x);

                // 0～2PI
                if (angle < 0)
                {
                    angle += 6.2831853;
                }

                // 0～1
                float angleUV =
                    angle / 6.2831853;

                // 消去マスク
                float erased =
                    SAMPLE_TEXTURE2D(
                        _AngleMask,
                        sampler_AngleMask,
                        float2(angleUV, 0.5)
                    ).r;

                // 消去適用
                ring *= (1.0 - erased);

                // アルファ
                color.a *= ring;

                return color;
            }

            ENDHLSL
        }
    }
}