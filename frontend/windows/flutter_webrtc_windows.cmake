# flutter_webrtc 1.8.0 resolves renderer streams through remote_streams_, but
# Unified Plan's OnTrack only registers the track. Register the received streams
# before notifying Dart, so the renderer can resolve them by peer and stream ID.
# Build the corrected source locally, leaving the pub cache and Android intact.
get_target_property(webrtc_plugin_dir flutter_webrtc_plugin SOURCE_DIR)
get_target_property(webrtc_sources flutter_webrtc_plugin SOURCES)
set(webrtc_peer_source "../common/cpp/src/flutter_peerconnection.cc")
list(FIND webrtc_sources "${webrtc_peer_source}" webrtc_peer_index)

if(NOT webrtc_peer_index EQUAL -1)
  set(webrtc_peer_file "${webrtc_plugin_dir}/${webrtc_peer_source}")
  set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${webrtc_peer_file}")
  file(READ "${webrtc_peer_file}" webrtc_original)
  string(REPLACE
    "  for (scoped_refptr<RTCMediaStream> item : streams.std_vector()) {\n    streams_info.push_back(EncodableValue(mediaStreamToMap(item, id_)));"
    "  for (scoped_refptr<RTCMediaStream> item : streams.std_vector()) {\n    remote_streams_[item->id().std_string()] = item;\n    streams_info.push_back(EncodableValue(mediaStreamToMap(item, id_)));"
    webrtc_patched "${webrtc_original}")

  if(NOT webrtc_patched STREQUAL webrtc_original)
    set(webrtc_patched_file "${CMAKE_CURRENT_BINARY_DIR}/flutter_peerconnection_windows.cc")
    set(webrtc_previous "")
    if(EXISTS "${webrtc_patched_file}")
      file(READ "${webrtc_patched_file}" webrtc_previous)
    endif()
    if(NOT webrtc_previous STREQUAL webrtc_patched)
      file(WRITE "${webrtc_patched_file}" "${webrtc_patched}")
    endif()
    list(REMOVE_AT webrtc_sources ${webrtc_peer_index})
    list(APPEND webrtc_sources "${webrtc_patched_file}")
    set_property(TARGET flutter_webrtc_plugin PROPERTY SOURCES "${webrtc_sources}")
    message(STATUS "flutter_webrtc: Windows Unified Plan renderer fix enabled.")
  else()
    message(STATUS "flutter_webrtc: OnTrack source changed; using the plugin's implementation.")
  endif()
endif()
