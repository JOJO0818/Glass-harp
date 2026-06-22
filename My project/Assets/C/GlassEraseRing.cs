using UnityEngine;
using UnityEngine.InputSystem;

public class GlassEraseRing : MonoBehaviour
{
    [Header("Target Material")]
    public Material targetMaterial;

    [Header("Mask Resolution")]
    public int maskResolution = 1024;

    [Header("Erase Width")]
    public int eraseWidth = 20;

    [Header("Debug")]
    public bool resetOnRKey = true;

    private Texture2D angleMask;

    void Start()
    {
        // 1次元マスク生成
        angleMask =
            new Texture2D(
                maskResolution,
                1,
                TextureFormat.RFloat,
                false
            );

        // 全部黒
        for (int x = 0; x < maskResolution; x++)
        {
            angleMask.SetPixel(
                x,
                0,
                Color.black
            );
        }

        angleMask.wrapMode =
            TextureWrapMode.Repeat;

        angleMask.filterMode =
            FilterMode.Bilinear;

        angleMask.Apply();

        // Materialへ設定
        targetMaterial.SetTexture(
            "_AngleMask",
            angleMask
        );
    }

    void Update()
    {
        if (Mouse.current == null)
            return;

        // 左クリック中
        if (Mouse.current.leftButton.isPressed)
        {
            Vector2 mousePos =
                Mouse.current.position.ReadValue();

            // 画面中心
            Vector2 center =
                new Vector2(
                    Screen.width * 0.5f,
                    Screen.height * 0.5f
                );

            // 中心→マウス方向
            Vector2 dir =
                (mousePos - center).normalized;

            // ★ 修正済み角度
            float angle =
                Mathf.Atan2(-dir.y, -dir.x);

            // 0～2PI
            if (angle < 0)
            {
                angle += Mathf.PI * 2f;
            }

            // 0～1
            float angle01 =
                angle / (Mathf.PI * 2f);

            // マスク座標
            int pixel =
                Mathf.RoundToInt(
                    angle01 * maskResolution
                );

            // 横幅付きで消す
            for (int i = -eraseWidth; i <= eraseWidth; i++)
            {
                int px = pixel + i;

                // ループ
                if (px < 0)
                    px += maskResolution;

                if (px >= maskResolution)
                    px -= maskResolution;

                angleMask.SetPixel(
                    px,
                    0,
                    Color.white
                );
            }

            angleMask.Apply();
        }

        // Rキーでリセット
        if (resetOnRKey &&
            Keyboard.current.rKey.wasPressedThisFrame)
        {
            ResetMask();
        }
    }

    void ResetMask()
    {
        for (int x = 0; x < maskResolution; x++)
        {
            angleMask.SetPixel(
                x,
                0,
                Color.black
            );
        }

        angleMask.Apply();
    }
}