import 'package:flutter_gpu/gpu.dart' as gpu;

Map<String,gpu.ShaderLibrary?> _shaderLibrary = {};
Future<gpu.ShaderLibrary> shaderLibrary(String bundle,{String? package}) async {
  String path = 'build/shaderbundles/$bundle.shaderbundle';
  if(package != null){
    path = 'packages/$package/build/shaderbundles/$bundle.shaderbundle';
  }
  if (_shaderLibrary[bundle] != null) {
    return _shaderLibrary[bundle]!;
  }
  _shaderLibrary[bundle] = await gpu.ShaderLibrary.fromAsset(path);
  if (_shaderLibrary[bundle] != null) {
    return _shaderLibrary[bundle]!;
  }

  throw Exception("Failed to load shader bundle! ($path)");
}