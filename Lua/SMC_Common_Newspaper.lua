local SMC_Common_Newspaper = {}
SMC_Common_Newspaper.DataClassPath = "Module/CommonSubModule/SubModule_Newspaper/ModuleSystem/Data/lt_CSM_N_NewspaperData"
local NewspaperConfig = {
  Tables = {
    PublicConst = "P_Newspaper_Const",
    PublicMessage = "P_Newspaper_Message",
    ClientConst = "C_Newspaper_Const",
    ClientMessage = "C_Newspaper_Message",
    Source = "C_Newspaper_Source",
    Tag = "C_Newspaper_Tag",
    GreenComment = "C_Newspaper_GreenComment",
    PublishFeedback = "C_Newspaper_PublishFeedback"
  },
  SlotOrder = {
    "Main",
    "Sub1",
    "Sub2",
    "Sub3"
  },
  MainSlotIndex = 1,
  PrimaryTagIndex = 1,
  EmptyMessageID = 0,
  InvalidID = 0,
  ImageFieldBySlot = {
    Main = "Image_Main",
    Sub1 = "Image_Sub1",
    Sub2 = "Image_Sub2",
    Sub3 = "Image_Sub3"
  },
  MessagePicSlotsKey = "HasPicMessageSlots",
  GreenBubbleDurationKey = "GreenBubbleDuration",
  DefaultGreenBubbleDuration = 3,
  GreenAvatarPathKey = "GreenAvatarPath",
  PublishNpcAvatar1PathKey = "PublishNpcAvatar1Path",
  PublishNpcAvatar2PathKey = "PublishNpcAvatar2Path",
  PublishNpcAvatar3PathKey = "PublishNpcAvatar3Path",
  PublishNpcAvatar4PathKey = "PublishNpcAvatar4Path",
  RewardIdKey = "RewardId",
  SourceDescFormatID = 1990600013,
  Period = {
    RefreshDurationKey = "RefreshDuration",
    SecondsPerDay = 86400,
    SyncRetrySeconds = 5
  },
  Comment = {HighLevelMinMessageCount = 3},
  Feedback = {
    GeneralTagID = 0,
    TagFeedbackCount = 2,
    GeneralFeedbackCount = 2
  }
}
NewspaperConfig.SlotCount = #NewspaperConfig.SlotOrder
SMC_Common_Newspaper.NewspaperConfig = NewspaperConfig
return SMC_Common_Newspaper
