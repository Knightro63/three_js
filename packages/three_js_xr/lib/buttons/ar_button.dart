import 'package:material_ui/material_ui.dart';
import 'package:three_js_xr/three_js_xr.dart';
import 'package:three_js_angle_renderer/three_js_angle_renderer.dart';

class ARButton extends StatefulWidget{
  const ARButton({super.key,required this.renderer});
  final AngleRenderer? renderer;

  @override
  createState() => _State();
}

class _State extends State<ARButton>{
  bool started = false;
  bool disabled = false;
  bool xrSessionIsGranted = false;
  XRSession? currentSession;

  @override
  void initState(){
    super.initState();
    xrSystem?.addListener( 'sessiongranted', (){
			xrSessionIsGranted = true;
		});

		xrSystem?.isSupported( 'immersive-ar' ).then( ( supported ) {
      WidgetsBinding.instance.addPostFrameCallback((_){
        if(!supported){
          disabled = true;
        }
      });
    });
  }

  Future<void> onSessionEnded() async{
    currentSession?.removeListener( 'end', onSessionEnded );
    currentSession = null;
    started = false;
  }

  Future<void> onSessionStarted(XRSession session) async{
    (widget.renderer!.xr as WebXRWorker).setReferenceSpaceType( 'local' );
    await (widget.renderer!.xr as WebXRWorker).setSession(currentSession);
    widget.renderer?.onXRSessionStart(null);
    session.addListener( 'end', onSessionEnded );
    started = true;
  }

  void button() async{
    if(!started){
      xrSystem?.requestInit('immersive-ar', {
      'optionalFeatures': [
        'local-floor',
        'bounded-floor',
        'layers']
      }).then((s){
        currentSession = s;
        onSessionStarted(currentSession!);
      });
    }
    else{
      onSessionEnded();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: InkWell(
        onTap: disabled?null:button,
        child: Container(
          width: 100,
          height: 50,
          margin: EdgeInsets.only(bottom: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(width: 2, color: Colors.white),
            borderRadius: BorderRadius.circular(10)
          ),
          child: Text(
            disabled?'AR NOT SUPPORTED':
            !started?'START AR':'STOP AR'
          ),
        ),
      )
    );
  }
}