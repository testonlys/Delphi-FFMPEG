program dumpframe;

{$APPTYPE CONSOLE}

{$R *.res}

uses
  WinApi.Windows,
  System.SysUtils,
  System.Classes,
  VCL.Graphics,
  Vcl.Imaging.jpeg,
  ffmpeg_types,
  libavcodec,
  libavdevice,
  libavfilter,
  libavformat,
  libavutil,
  libpostproc,
  libswresample,
  libswscale,
  FH.FFMPEG.PROBE in '..\mediainfo\FH.FFMPEG.PROBE.pas';

procedure usage();
begin
  writeln(format('Usage: %s -i [filename] -o [frame number] -save [filename]', [ParamStr(0)]));
end;

procedure SaveToBitmap(frame_rgba: PAVFrame; width: integer; height: integer; var bitmap: TBitmap);
var
  i: integer;
begin
  bitmap.PixelFormat := pf32bit;
  bitmap.Width := width;
  bitmap.Height := height;
  for i := 0 to bitmap.Height - 1 do
    CopyMemory(bitmap.ScanLine[i], pointer(integer(frame_rgba.data[0]) + bitmap.Width * 4 * i), bitmap.Width * 4);
end;

var
  ret: integer = 0;
  pkt: PAVPacket = nil;
  fmt_ctx: PAVFormatContext = nil;
  input_file: string;
  st: PAVStream = nil;
  codec_ctx: PAVCodecContext = nil;
  codec: PAVCodec = nil;
  frame: PAVFrame = nil;
  frame_rgba: PAVFrame = nil;
  scale_ctx: PSwsContext = nil;
  video_stream_idx: integer;
  frame_index: integer;
  jpeg_filename: string;
  arg_o: string;
  frame_bitmap: TBitmap;
  frame_jpeg: TJPEGImage;
begin
  try
    ReportMemoryLeaksOnShutdown := true;

    if ParamCount < 3 then
    begin
      usage();
      exit;
    end;

    if not FindCmdLineSwitch('i', input_file, True) then
    begin
      usage();
      exit;
    end;

    frame_index := 0;
    if FindCmdLineSwitch('o', arg_o, True) then
      frame_index := strtoint(arg_o);

    if not FindCmdLineSwitch('save', jpeg_filename, True) then
      jpeg_filename := '.\dump.jpeg';

    fmt_ctx := avformat_alloc_context();
    if not assigned(fmt_ctx) then
      raise Exception.Create('Error allocate avformat context');

    ret := avformat_open_input(fmt_ctx, PAnsiChar(ansistring(input_file)), nil, nil);
    if ret < 0 then
      raise Exception.Create('Could not open input');

    ret := avformat_find_stream_info(fmt_ctx, nil);
    if ret < 0 then
      raise Exception.Create('Could not find stream information');

    av_dump_format(fmt_ctx, 0, PAnsiChar(ansistring(input_file)), 0);

    codec := nil;
    ret := av_find_best_stream(fmt_ctx, AVMEDIA_TYPE_VIDEO, -1, -1, codec, 0);
    if ret < 0 then
      raise Exception.CreateFmt('Could not find %s stream', [string(ansistring(av_get_media_type_string(AVMEDIA_TYPE_VIDEO)))]);

    video_stream_idx := ret;
    st := fmt_ctx.streams[video_stream_idx];

    codec := avcodec_find_decoder(st.codecpar.codec_id);
    if not Assigned(codec) then
      raise Exception.CreateFmt('Failed to find %s codec', [string(ansistring(avcodec_get_name(st.codecpar.codec_id)))]);

    codec_ctx := avcodec_alloc_context3(codec);
    if not Assigned(codec_ctx) then
      raise Exception.Create('Failed to allocate codec context');

    ret := avcodec_parameters_to_context(codec_ctx, st.codecpar);
    if ret < 0 then
      raise Exception.Create('Failed to copy codec parameters');

    ret := avcodec_open2(codec_ctx, codec, nil);
    if ret < 0 then
      raise Exception.CreateFmt('Failed to open %s codec', [string(ansistring(codec.name))]);

    frame := av_frame_alloc();
    if not Assigned(frame) then
      raise Exception.Create('Could not allocate frame');

    frame_rgba := av_frame_alloc();
    if not Assigned(frame_rgba) then
      raise Exception.Create('Could not allocate RGBA frame');

    ret := av_image_alloc(@frame_rgba.data[0], @frame_rgba.linesize[0], codec_ctx.width, codec_ctx.height, AV_PIX_FMT_RGB32, 1);
    if ret < 0 then
      raise Exception.Create('Could not allocate RGBA buffer');

    scale_ctx := sws_getContext(codec_ctx.width, codec_ctx.height, codec_ctx.pix_fmt, codec_ctx.width, codec_ctx.height, AV_PIX_FMT_RGB32,
      SWS_BICUBIC, nil, nil, nil);

    ret := av_seek_frame(fmt_ctx, st.index, frame_index, AVSEEK_FLAG_FRAME);
    if ret < 0 then
      raise Exception.CreateFmt('Error seeking to frame %d', [frame_index]);

    pkt := av_packet_alloc();
    if not Assigned(pkt) then
      raise Exception.Create('Could not allocate packet');

    while av_read_frame(fmt_ctx, pkt) >= 0 do
    begin
      try
        if pkt.stream_index <> st.index then
          Continue;

        ret := avcodec_send_packet(codec_ctx, pkt);
        if ret < 0 then
          raise Exception.CreateFmt('Error submitting packet (%s)', [string(av_err2str(ret))]);

        while ret >= 0 do
        begin
          ret := avcodec_receive_frame(codec_ctx, frame);
          if ret = AVERROR_EAGAIN then
            Break;
          if ret = AVERROR_EOF then
            Break;
          if ret < 0 then
            raise Exception.CreateFmt('Error decoding video frame (%s)', [string(av_err2str(ret))]);

          sws_scale(scale_ctx, @frame.data, @frame.linesize, 0, codec_ctx.height, @frame_rgba.data, @frame_rgba.linesize);

          frame_bitmap := TBitmap.Create;
          try
            SaveToBitmap(frame_rgba, codec_ctx.width, codec_ctx.height, frame_bitmap);
            frame_jpeg := TJPEGImage.Create;
            try
              frame_jpeg.Assign(frame_bitmap);
              frame_jpeg.CompressionQuality := 90;
              frame_jpeg.Compress;
              frame_jpeg.SaveToFile(jpeg_filename);
            finally
              FreeAndNil(frame_jpeg);
            end;
          finally
            FreeAndNil(frame_bitmap);
          end;

          av_frame_unref(frame);
          ret := AVERROR_EOF;
          Break;
        end;
      finally
        av_packet_unref(pkt);
      end;

      if ret = AVERROR_EOF then
        Break;
    end;

    avcodec_free_context(codec_ctx);
    avformat_close_input(fmt_ctx);
    av_frame_free(frame);
    av_freep(@frame_rgba.data[0]);
    av_frame_free(frame_rgba);
    av_packet_free(pkt);
    sws_freeContext(scale_ctx);

    readln;
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
