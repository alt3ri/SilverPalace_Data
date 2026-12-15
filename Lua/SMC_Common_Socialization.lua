local SMC_Common_Socialization = {}
SMC_Common_Socialization.SensitiveWordToastID = 1011200008
SMC_Common_Socialization.NameCheckUnavailableToastID = 1011200012
SMC_Common_Socialization.LocIDs = {
  ReportSuccess = 1011300017,
  ReportFailed = 1011300029,
  ChatMuteUntilToast = 1011300018,
  ChatMutePermanentToast = 1011300026,
  RemarkNameInvalidToast = 1011200015
}
SMC_Common_Socialization.FriendListRequestRepeatCD = 1
SMC_Common_Socialization.PSRequestTimeoutSeconds = 10
SMC_Common_Socialization.PSRequestTimeoutToastID = 0
SMC_Common_Socialization.GooglePlayerGameEventMap = {
  Level = {
    EventName = "PlayerLevel",
    PropertyName = "levelamount"
  },
  RealtyLevel = {
    EventName = "RealtyLevel",
    PropertyName = "levelamount"
  },
  CharacterUnlockCount = {
    EventName = "CharacterUnlockCount",
    PropertyName = "rolecount"
  },
  MotiveUnlockCount = {
    EventName = "MotiveUnlockCount",
    PropertyName = "weaponcount"
  },
  IntelCenterLevel = {
    EventName = "IntelCenterLevel",
    PropertyName = "levelamount"
  }
}
SMC_Common_Socialization.FriendDataClass = require("Module/CommonSubModule/SubModule_Socialization/Data/FriendData")
SMC_Common_Socialization.FriendApplyDataClass = require("Module/CommonSubModule/SubModule_Socialization/Data/FriendApplyData")
SMC_Common_Socialization.BlacklistDataClass = require("Module/CommonSubModule/SubModule_Socialization/Data/BlacklistData")
SMC_Common_Socialization.FriendSearchResultDataClass = require("Module/CommonSubModule/SubModule_Socialization/Data/FriendSearchResultData")
SMC_Common_Socialization.ProfileDataClass = require("Module/CommonSubModule/SubModule_Socialization/Data/ProfileData")
SMC_Common_Socialization.ProfilePlatformDataClass = require("Module/CommonSubModule/SubModule_Socialization/Data/ProfilePlatformData")
SMC_Common_Socialization.ProfileDisplayCharacterDataClass = require("Module/CommonSubModule/SubModule_Socialization/Data/ProfileDisplayCharacterData")
SMC_Common_Socialization.ChatConversationDataClass = require("Module/CommonSubModule/SubModule_Socialization/Data/ChatConversationData")
SMC_Common_Socialization.ChatMessageDataClass = require("Module/CommonSubModule/SubModule_Socialization/Data/ChatMessageData")
return SMC_Common_Socialization
