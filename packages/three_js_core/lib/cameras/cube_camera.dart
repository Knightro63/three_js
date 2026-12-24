import 'package:three_js_core/cameras/index.dart';
import '../core/index.dart';
import 'package:three_js_math/three_js_math.dart';
import '../renderers/index.dart';

const bool isWeb = bool.fromEnvironment('dart.library.js_interop');

/// Creates 6 cameras that render to a [page:WebGLCubeRenderTarget].
/// 
/// ```
/// // Create cube render target
/// final cubeRenderTarget = WebGLCubeRenderTarget( 128, WebGLRenderTargetOptions({'generateMipmaps': true, 'minFilter': LinearMipmapLinearFilter }));
///
/// // Create cube camera
/// final cubeCamera = CubeCamera( 1, 100000, cubeRenderTarget );
/// scene.add( cubeCamera );
///
/// // Create car
/// final chromeMaterial = MeshLambertMaterial({MaterialProperty.color: 0xffffff, MaterialProperty.envMap: cubeRenderTarget.texture } );
/// final car = Mesh( carGeometry, chromeMaterial );
/// scene.add( car );
///
/// // Update the render target cube
/// car.visible = false;
/// cubeCamera.position.copy( car.position );
/// cubeCamera.update( renderer, scene );
///
/// // Render the scene
/// car.visible = true;
/// renderer.render( scene, camera );
/// ```
class CubeCamera extends Camera {
  /// The destination cube render target.
  late CubeRenderTarget renderTarget;

  late PerspectiveCamera cameraPX;
  late PerspectiveCamera cameraNX;
  late PerspectiveCamera cameraPY;
  late PerspectiveCamera cameraNY;
  late PerspectiveCamera cameraPZ;
  late PerspectiveCamera cameraNZ;

  double fov = 90;
  double aspect = 1;

  CubeCamera(double near, double far, this.renderTarget) {
    type = 'CubeCamera';

    cameraPX = PerspectiveCamera(fov, aspect, near, far);
    cameraPX.layers = layers;
    cameraPX.up.setValues(0, -1, 0);
    cameraPX.lookAt(Vector3(1, 0, 0));
    add(cameraPX);

    cameraNX = PerspectiveCamera(fov, aspect, near, far);
    cameraNX.layers = layers;
    cameraNX.up.setValues(0, -1, 0);
    cameraNX.lookAt(Vector3(-1, 0, 0));
    add(cameraNX);

    cameraPY = PerspectiveCamera(fov, aspect, near, far);
    cameraPY.layers = layers;
    cameraPY.up.setValues(0, 0, 1);
    cameraPY.lookAt(Vector3(0, 1, 0));
    add(cameraPY);

    cameraNY = PerspectiveCamera(fov, aspect, near, far);
    cameraNY.layers = layers;
    cameraNY.up.setValues(0, 0, -1);
    cameraNY.lookAt(Vector3(0, -1, 0));
    add(cameraNY);

    cameraPZ = PerspectiveCamera(fov, aspect, near, far);
    cameraPZ.layers = layers;
    cameraPZ.up.setValues(0, -1, 0);
    cameraPZ.lookAt(Vector3(0, 0, 1));
    add(cameraPZ);

    cameraNZ = PerspectiveCamera(fov, aspect, near, far);
    cameraNZ.layers = layers;
    cameraNZ.up.setValues(0, -1, 0);
    cameraNZ.lookAt(Vector3(0, 0, -1));
    add(cameraNZ);
  }

  /// [renderer]: The current WebGL renderer
  /// 
	/// [scene]: The current scene
  /// 
  /// Call this to update the [renderTarget].
  void update(Renderer renderer, Object3D scene) {
    if (parent == null) updateMatrixWorld(false);

    final currentRenderTarget = renderer.getRenderTarget();
		final currentToneMapping = renderer.toneMapping;
		final currentXrEnabled = renderer.xr.enabled;

		renderer.toneMapping = NoToneMapping;
    renderer.xr.enabled = false;

    final generateMipmaps = renderTarget.texture.generateMipmaps;

    renderTarget.texture.generateMipmaps = false;

    renderer.setRenderTarget(renderTarget, 0);
    renderer.render(scene, cameraPX);

    renderer.setRenderTarget(renderTarget, 1);
    renderer.render(scene, cameraNX);

    renderer.setRenderTarget(renderTarget, 2);
    renderer.render(scene, cameraPY);

    renderer.setRenderTarget(renderTarget, 3);
    renderer.render(scene, cameraNY);

    renderer.setRenderTarget(renderTarget, 4);
    renderer.render(scene, cameraPZ);

    renderer.setRenderTarget(renderTarget, 5);
    renderer.render(scene, cameraNZ);

    if(!isWeb){
      renderer.setRenderTarget(renderTarget, 5, 1);
      renderer.render(scene, cameraNZ);
    }

    renderTarget.texture.generateMipmaps = generateMipmaps;

    renderer.setRenderTarget(currentRenderTarget);
    
		renderer.toneMapping = currentToneMapping;
    renderer.xr.enabled = currentXrEnabled;

    renderTarget.texture.needsPMREMUpdate = true;
  }

  @override
  void dispose(){
    super.dispose();
    cameraNX.dispose();
    cameraNY.dispose();
    cameraNZ.dispose();
    cameraPX.dispose();
    cameraPY.dispose();
    cameraPZ.dispose();
  }
}
