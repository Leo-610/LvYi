/** 云端社交：评论 / 点赞 */

export class DiaryComment {
  id: string = '';
  diaryId: string = '';
  userId: string = '';
  content: string = '';
  createdAt: string = '';
  nickname: string = '旅友';
}

export class DiaryLikeState {
  diaryId: string = '';
  likeCount: number = 0;
  likedByMe: boolean = false;
}
