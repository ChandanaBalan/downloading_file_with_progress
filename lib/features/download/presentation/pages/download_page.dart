import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/endpoints.dart';

import '../cubit/download_cubit.dart';
import '../cubit/download_state.dart';
import '../widgets/progress_widget.dart';
import '../widgets/status_widget.dart';

class DownloadPage extends StatelessWidget {
  const DownloadPage({super.key});

  /// URL MUST come from endpoint abstraction
  String get _fileUrl =>
      Endpoints.buildDownloadUrl("files/100Mb.dat");

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DownloadCubit>();

    return Scaffold(
      appBar: AppBar(title: const Text("Large File Downloader")),
      body: SafeArea(
        child: BlocBuilder<DownloadCubit, DownloadState>(
          builder: (context, state) {
            /// ---------------- INITIAL ----------------
            if (state is DownloadInitial) {
              return _buildInitial(cubit);
            }

            /// ---------------- DOWNLOADING ----------------
            if (state is Downloading) {
              return _buildDownloading(cubit, state);
            }

            /// ---------------- PROCESSING ----------------
            if (state is Processing) {
              return const Center(
                child: StatusWidget(
                  text: "File downloaded. Processing in background...",
                ),
              );
            }

            /// ---------------- COMPLETED ----------------
            if (state is Completed) {
              return _buildCompleted(cubit, state);
            }

            /// ---------------- CANCELLED ----------------
            if (state is Cancelled) {
              return _buildCancelled(cubit);
            }

            /// ---------------- ERROR ----------------
            if (state is ErrorState) {
              return _buildError(cubit, state);
            }

            return const SizedBox();
          },
        ),
      ),
    );
  }

  /// ---------------- UI BUILDERS ----------------

  Widget _buildInitial(DownloadCubit cubit) {
    return Center(
      child: ElevatedButton(
        onPressed: () => cubit.startDownload(_fileUrl),
        child: const Text("Start Download"),
      ),
    );
  }

  Widget _buildDownloading(DownloadCubit cubit, Downloading state) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text("Downloading..."),
          const SizedBox(height: 16),

          /// Progress UI (handles known & unknown size)
          ProgressWidget(progress: state.progress),

          const SizedBox(height: 24),

          ElevatedButton(
            onPressed: cubit.cancel,
            child: const Text("Cancel Download"),
          ),
        ],
      ),
    );
  }

  Widget _buildCompleted(DownloadCubit cubit, Completed state) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text("Download & Processing Completed"),
          const SizedBox(height: 16),

          Text("File Path: ${state.result.filePath}"),
          Text("Size: ${state.result.size} bytes"),
          Text("Summary: ${state.result.summary}"),

          const SizedBox(height: 24),

          ElevatedButton(
            onPressed: () => cubit.startDownload(_fileUrl),
            child: const Text("Download Again"),
          ),
        ],
      ),
    );
  }

  Widget _buildCancelled(DownloadCubit cubit) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text("Download Cancelled"),
          const SizedBox(height: 16),

          ElevatedButton(
            onPressed: () => cubit.startDownload(_fileUrl),
            child: const Text("Start Again"),
          ),
        ],
      ),
    );
  }

  Widget _buildError(DownloadCubit cubit, ErrorState state) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Error: ${state.failure.message}"),
            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: () => cubit.retry(_fileUrl),
              child: const Text("Retry"),
            ),
          ],
        ),
      ),
    );
  }
}