{$POINTERMATH ON}
{$MINENUMSIZE 4} (* use 4-byte enums *)
{$WRITEABLECONST ON}

  (*
    * FF_API_* defines may be placed below to indicate public API that will be
    * dropped at a future version bump. The defines themselves are not part of
    * the public API and may change, break or disappear at any time.
  *)
const
{$REGION 'libavutil'}
  LIBAVUTIL_VERSION_MAJOR     = 60;
  LIBAVUTIL_VERSION_MAJOR_STR = '60';
  LIBAVUTIL_VERSION_MINOR     = 26;
  LIBAVUTIL_VERSION_MICRO     = 101;
  FFMPEG_VERSION              = '8.1.1';
  LIBAVUTIL_VERSION_INT     = ((LIBAVUTIL_VERSION_MAJOR shl 16) or (LIBAVUTIL_VERSION_MINOR shl 8) or LIBAVUTIL_VERSION_MICRO);
{$ENDREGION}

{$REGION 'libswscale'}
  LIBSWSCALE_VERSION_MAJOR     = 9;
  LIBSWSCALE_VERSION_MAJOR_STR = '9';
  LIBSWSCALE_VERSION_MINOR     = 5;
  LIBSWSCALE_VERSION_MICRO     = 101;
{$ENDREGION}

{$REGION 'libavcodec'}
  LIBAVCODEC_VERSION_MAJOR     = 62;
  LIBAVCODEC_VERSION_MAJOR_STR = '62';
  LIBAVCODEC_VERSION_MINOR     = 28;
  LIBAVCODEC_VERSION_MICRO     = 101;
{$ENDREGION}

{$REGION 'avdevice'}
  LIBAVDEVICE_VERSION_MAJOR     = 62;
  LIBAVDEVICE_VERSION_MAJOR_STR = '62';
  LIBAVDEVICE_VERSION_MINOR     = 3;
  LIBAVDEVICE_VERSION_MICRO     = 101;
{$ENDREGION}

{$REGION 'avformat'}
  LIBAVFORMAT_VERSION_MAJOR     = 62;
  LIBAVFORMAT_VERSION_MAJOR_STR = '62';
  LIBAVFORMAT_VERSION_MINOR     = 12;
  LIBAVFORMAT_VERSION_MICRO     = 101;
{$ENDREGION}

{$REGION 'postproc'}
  LIBPOSTPROC_VERSION_MAJOR     = 58;
  LIBPOSTPROC_VERSION_MAJOR_STR = '58';
  LIBPOSTPROC_VERSION_MINOR     = 3;
  LIBPOSTPROC_VERSION_MICRO     = 100;
{$ENDREGION}

{$REGION 'swresample.h'}
  LIBSWRESAMPLE_VERSION_MAJOR     = 6;
  LIBSWRESAMPLE_VERSION_MAJOR_STR = '6';
  LIBSWRESAMPLE_VERSION_MINOR     = 3;
  LIBSWRESAMPLE_VERSION_MICRO     = 101;
{$ENDREGION}

{$REGION 'avfilter.h'}
  LIBAVFILTER_VERSION_MAJOR     = 11;
  LIBAVFILTER_VERSION_MAJOR_STR = '11';
  LIBAVFILTER_VERSION_MINOR     = 14;
  LIBAVFILTER_VERSION_MICRO     = 101;
{$ENDREGION}

const
{$IFDEF MSWINDOWS}
  swscale_dll    = 'swscale-' + LIBSWSCALE_VERSION_MAJOR_STR + '.dll';
  avutil_dll     = 'avutil-' + LIBAVUTIL_VERSION_MAJOR_STR + '.dll';
  avcodec_dll    = 'avcodec-' + LIBAVCODEC_VERSION_MAJOR_STR + '.dll';
  avdevice_dll   = 'avdevice-' + LIBAVDEVICE_VERSION_MAJOR_STR + '.dll';
  avformat_dll   = 'avformat-' + LIBAVFORMAT_VERSION_MAJOR_STR + '.dll';
  postproc_dll   = 'postproc-' + LIBPOSTPROC_VERSION_MAJOR_STR + '.dll';
  swresample_dll = 'swresample-' + LIBSWRESAMPLE_VERSION_MAJOR_STR + '.dll';
  avfilter_dll   = 'avfilter-' + LIBAVFILTER_VERSION_MAJOR_STR + '.dll';
{$ENDIF}

{$IFDEF LINUX}
  swscale_dll    = 'libswscale.so.' + LIBSWSCALE_VERSION_MAJOR_STR;
  avutil_dll     = 'libavutil.so.' + LIBAVUTIL_VERSION_MAJOR_STR;
  avcodec_dll    = 'libavcodec.so.' + LIBAVCODEC_VERSION_MAJOR_STR;
  avdevice_dll   = 'libavdevice.so.' + LIBAVDEVICE_VERSION_MAJOR_STR;
  avformat_dll   = 'libavformat.so.' + LIBAVFORMAT_VERSION_MAJOR_STR;
  postproc_dll   = 'libpostproc.so.' + LIBPOSTPROC_VERSION_MAJOR_STR;
  swresample_dll = 'libswresample.so.' + LIBSWRESAMPLE_VERSION_MAJOR_STR;
  avfilter_dll   = 'libavfilter.so.' + LIBAVFILTER_VERSION_MAJOR_STR;
{$ENDIF}

{$IFDEF ANDROID}
  swscale_dll    = 'libswscale.so';
  avutil_dll     = 'libavutil.so';
  avcodec_dll    = 'libavcodec.so';
  avdevice_dll   = 'libavdevice.so';
  avformat_dll   = 'libavformat.so';
  postproc_dll   = 'libpostproc.so';
  swresample_dll = 'libswresample.so';
  avfilter_dll   = 'libavfilter.so';
{$ENDIF}
