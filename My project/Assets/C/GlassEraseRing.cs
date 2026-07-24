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
        if (targetMaterial == null)
        {
            Renderer renderer = GetComponent<Renderer>();

            if (renderer != null)
            {
                targetMaterial = renderer.material;
            }
        }

        angleMask =
            new Texture2D(
                maskResolution,
                1,
                TextureFormat.R8,
                false
            );

        angleMask.wrapMode =
            TextureWrapMode.Repeat;

        angleMask.filterMode =
            FilterMode.Bilinear;

        ResetMaskPixels();

        angleMask.Apply();

        if (targetMaterial != null)
        {
            targetMaterial.SetTexture(
                "_AngleMask",
                angleMask
            );
        }
        else
        {
            Debug.LogError(
                "targetMaterial が設定されていません。Quad と同じ GameObject に付けるか、Material を指定してください。"
            );
        }
    }

    void Update()
    {
        if (angleMask == null)
            return;

        if (Mouse.current == null)
            return;

        if (Mouse.current.leftButton.isPressed)
        {
            Vector2 mousePos =
                Mouse.current.position.ReadValue();

            Vector2 center =
                new Vector2(
                    Screen.width * 0.5f,
                    Screen.height * 0.5f
                );

            Vector2 dir =
                mousePos - center;

            if (dir.sqrMagnitude < 0.001f)
                return;

            dir.Normalize();

            float angle =
                Mathf.Atan2(
                    dir.y,
                    dir.x
                );

            if (angle < 0f)
            {
                angle += Mathf.PI * 2f;
            }

            float angle01 =
                angle / (Mathf.PI * 2f);

            int pixel =
                Mathf.RoundToInt(
                    angle01 * (maskResolution - 1)
                );

            for (int i = -eraseWidth; i <= eraseWidth; i++)
            {
                int px =
                    (pixel + i + maskResolution) % maskResolution;

                angleMask.SetPixel(
                    px,
                    0,
                    Color.white
                );
            }

            angleMask.Apply();
        }

        if (resetOnRKey &&
            Keyboard.current != null &&
            Keyboard.current.rKey.wasPressedThisFrame)
        {
            ResetMask();
        }
    }

    void ResetMask()
    {
        ResetMaskPixels();

        angleMask.Apply();
    }

    void ResetMaskPixels()
    {
        for (int x = 0; x < maskResolution; x++)
        {
            angleMask.SetPixel(
                x,
                0,
                Color.black
            );
        }
    }
}