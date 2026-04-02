// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'compression_job.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CompressionJobAdapter extends TypeAdapter<CompressionJob> {
  @override
  final int typeId = 0;

  @override
  CompressionJob read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CompressionJob(
      id: fields[0] as String,
      createdAt: fields[1] as DateTime,
      inputPath: fields[2] as String,
      inputName: fields[3] as String,
      inputSizeBytes: fields[4] as int,
      inputDurationMs: fields[5] as int,
      outputPath: fields[6] as String?,
      outputSizeBytes: fields[7] as int?,
      jobType: fields[8] as String,
      status: fields[9] as String,
      preset: fields[10] as String,
    );
  }

  @override
  void write(BinaryWriter writer, CompressionJob obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.createdAt)
      ..writeByte(2)
      ..write(obj.inputPath)
      ..writeByte(3)
      ..write(obj.inputName)
      ..writeByte(4)
      ..write(obj.inputSizeBytes)
      ..writeByte(5)
      ..write(obj.inputDurationMs)
      ..writeByte(6)
      ..write(obj.outputPath)
      ..writeByte(7)
      ..write(obj.outputSizeBytes)
      ..writeByte(8)
      ..write(obj.jobType)
      ..writeByte(9)
      ..write(obj.status)
      ..writeByte(10)
      ..write(obj.preset);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CompressionJobAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
