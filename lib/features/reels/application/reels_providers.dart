import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:youtube_hub/features/reels/data/reels_repository.dart";
import "../data/models/comment.dart";
import "../data/models/reel.dart";
import "../data/repositories/reels_repository.dart";

class CurrentReelIndex extends Notifier<int>{
    @override
    int build() => 0;

    void set(int index)=> state = index;
}

final currentReelIndexProvider = NotifierProvider<CurrentReelIndex,int>(CurrentReelIndex.new);

class ReelsNotifier extends AsyncNotifier<List<Reel>>{
    int _page = 1;
    bool _hasMore = true;
    bool _isLoadingMore = false;

    ReelsRepository get _repo => ref.read(reelsRepositoryProvider);
    @override
    Future<List<Reel>> build() async{
        _page = 1;
        _hasMore = true;
        _isLoadingMore = false;
        final result = await _repo.fetchReels(page: _page);
        _hasMore = result.hasMore;
    }

    //Pull to referesh
    Future<void> referesh() async{
        ref.invalidateSelf();
        await future;
    }

    Future<void> loadMore() async{
        final current = state.value;
        if(current == null || _isLoadingMore || !_hasMore) return;

        _isLoadingMore = true;
        try{
            final result = await _repo.fetchReels(page: _page + 1);
            _page++;
            _hasMore = result.hasMore;

            final latest = state.value ?? current;
            state = AsyncData([...latest,...result.reels]); 
        }catch(_){
            
        }finally{
            _isLoadingMore = false;
        }
    }

    Future<void> toggleLike(String reelId) async{
        final reel = _find(reelId);
        if(reel == null) return;

        final willLike = !reel.isLiked;
    }
}