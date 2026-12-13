"""Converts the 4x model used for High-Resolution Art to ONNX, for the Windows build to build the art pack itself with ONNX Runtime and DirectML
(OnnxUpscaler.swift). The Mac uses convert_model.py (Core ML) instead.

    <venv with torch, spandrel, onnx, onnxruntime>/python -I re/tools/convert_onnx.py 4xHDcubeDigital-A.pth OUT_DIR

Writes OUT_DIR/HDCube.onnx: input "image" 1x3xHxW float RGB in 0..1, output "upscaled" 1x3x4Hx4W, any H and W (the builder sends the 70 sizes
of PixelPackBuilder.bucket), fp32 weights, opset 17. Then checks ONNX Runtime on the CPU against PyTorch at a few sizes, one of them not a
multiple of 32, and fails if the pictures differ by more than 1e-4.
"""
import os, sys

SIZES = [(32, 32), (200, 320), (37, 45)]
TOLERANCE = 1e-4


def main():
    if len(sys.argv) != 3: sys.exit(__doc__)
    import numpy as np, onnxruntime as ort, torch
    from spandrel import ModelLoader                    # loads .pth files through a restricted unpickler
    model = ModelLoader().load_from_file(sys.argv[1])
    if model.scale != 4: sys.exit('need a 4x model')
    net = model.model.eval().float()
    os.makedirs(sys.argv[2], exist_ok=True)
    out = os.path.join(sys.argv[2], 'HDCube.onnx')
    torch.onnx.export(net, torch.rand(1, 3, 64, 64), out, dynamo=False, opset_version=17, input_names=['image'], output_names=['upscaled'],
                      dynamic_axes={'image': {2: 'h', 3: 'w'}, 'upscaled': {2: 'h4', 3: 'w4'}})
    session = ort.InferenceSession(out, providers=['CPUExecutionProvider'])
    rng = np.random.default_rng(1)
    for h, w in SIZES:
        x = rng.random((1, 3, h, w), dtype=np.float32)
        with torch.no_grad(): want = net(torch.from_numpy(x)).numpy()
        got = session.run(['upscaled'], {'image': x})[0]
        diff = float(np.abs(got - want).max())
        print(f'{h}x{w}: output {got.shape[2]}x{got.shape[3]}, max difference {diff:.2e}')
        if got.shape != (1, 3, 4 * h, 4 * w) or diff > TOLERANCE: sys.exit(f'{out} differs from the PyTorch model at {h}x{w}')
    print(out)


if __name__ == '__main__':
    main()
