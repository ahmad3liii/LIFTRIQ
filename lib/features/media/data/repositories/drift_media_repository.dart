import '../../domain/entities/media_asset.dart';
import '../../domain/entities/media_blob.dart';
import '../../domain/entities/media_thumbnail.dart';
import '../../domain/repositories/media_repository.dart';
import '../database/media_dao.dart';
import '../mappers/media_mapper.dart';

final class DriftMediaRepository implements MediaRepository {
  DriftMediaRepository({
    required MediaDao mediaDao,
    MediaMapper mapper = const MediaMapper(),
  }) : _mediaDao = mediaDao,
       _mapper = mapper;

  final MediaDao _mediaDao;
  final MediaMapper _mapper;

  @override
  Future<void> createBlob(MediaBlob blob) async {
    await _mediaDao.createBlob(_mapper.toBlobCompanion(blob));
  }

  @override
  Future<MediaBlob?> getBlob(String id) async {
    final model = await _mediaDao.getBlob(id);
    return model == null ? null : _mapper.toDomainBlob(model);
  }

  @override
  Future<MediaBlob?> getBlobByContentHash(String contentHash) async {
    final model = await _mediaDao.getBlobByContentHash(contentHash);
    return model == null ? null : _mapper.toDomainBlob(model);
  }

  @override
  Future<bool> updateBlob(MediaBlob blob) =>
      _mediaDao.updateBlob(_mapper.toDatabaseBlob(blob));

  @override
  Future<bool> softDeleteBlob(String id, int deletedAt) async =>
      await _mediaDao.softDeleteBlob(id, deletedAt) > 0;

  @override
  Future<bool> restoreBlob(String id, int updatedAt) async =>
      await _mediaDao.restoreBlob(id, updatedAt) > 0;

  @override
  Future<void> createAsset(MediaAsset asset) async {
    await _mediaDao.createAsset(_mapper.toAssetCompanion(asset));
  }

  @override
  Future<MediaAsset?> getAsset(String id) async {
    final model = await _mediaDao.getAsset(id);
    return model == null ? null : _mapper.toDomainAsset(model);
  }

  @override
  Future<List<MediaAsset>> getActiveAssets() async {
    final models = await _mediaDao.getActiveAssets();
    return models.map(_mapper.toDomainAsset).toList(growable: false);
  }

  @override
  Future<bool> updateAsset(MediaAsset asset) =>
      _mediaDao.updateAsset(_mapper.toDatabaseAsset(asset));

  @override
  Future<bool> softDeleteAsset(String id, int deletedAt) async =>
      await _mediaDao.softDeleteAsset(id, deletedAt) > 0;

  @override
  Future<bool> restoreAsset(String id, int updatedAt) async =>
      await _mediaDao.restoreAsset(id, updatedAt) > 0;

  @override
  Future<void> createThumbnail(MediaThumbnail thumbnail) async {
    await _mediaDao.createThumbnail(_mapper.toThumbnailCompanion(thumbnail));
  }

  @override
  Future<MediaThumbnail?> getThumbnail(String id) async {
    final model = await _mediaDao.getThumbnail(id);
    return model == null ? null : _mapper.toDomainThumbnail(model);
  }

  @override
  Future<List<MediaThumbnail>> getThumbnailsForAsset(String assetId) async {
    final models = await _mediaDao.getThumbnailsForAsset(assetId);
    return models.map(_mapper.toDomainThumbnail).toList(growable: false);
  }

  @override
  Future<bool> updateThumbnail(MediaThumbnail thumbnail) =>
      _mediaDao.updateThumbnail(_mapper.toDatabaseThumbnail(thumbnail));

  @override
  Future<bool> softDeleteThumbnail(String id, int deletedAt) async =>
      await _mediaDao.softDeleteThumbnail(id, deletedAt) > 0;

  @override
  Future<bool> restoreThumbnail(String id, int updatedAt) async =>
      await _mediaDao.restoreThumbnail(id, updatedAt) > 0;
}
