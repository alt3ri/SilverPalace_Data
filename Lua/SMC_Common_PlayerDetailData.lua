local SMC_Common_PlayerDetailData = {}
SMC_Common_PlayerDetailData.CoinItemID = 1
SMC_Common_PlayerDetailData.RMBDiamondItemID = 770001
SMC_Common_PlayerDetailData.ThoughtSandItemID = 770013
SMC_Common_PlayerDetailData.BindDiamondItemID = 770002
SMC_Common_PlayerDetailData.ErrorMsg_ItemFull = 1010700136
SMC_Common_PlayerDetailData.ErrorMsg_FullToMail = 1010700137
SMC_Common_PlayerDetailData.ErrorMsg_BagFull = 1010700132
SMC_Common_PlayerDetailData.MainRoleID = 1001
SMC_Common_PlayerDetailData.TransID_Level = 1010700061
SMC_Common_PlayerDetailData.SP_CHARACTER_DEFAULT_SKIN_ID = 999
SMC_Common_PlayerDetailData.EnterBigWorldAudio = 500058
SMC_Common_PlayerDetailData.ItemUseConditionType = {
  CommonConfirm = 0,
  OverrideBuffConfirm = 1,
  SelectCharacter = 2,
  SatietyAvailable = 3
}
SMC_Common_PlayerDetailData.Const = {TEMP_TEAM_INDEX = 0}
SMC_Common_PlayerDetailData.ItemUseConditionDetail = {
  [SMC_Common_PlayerDetailData.ItemUseConditionType.CommonConfirm] = {
    Name = "CommonConfirm",
    Desc = "\233\156\128\232\166\129\233\128\154\231\148\168\231\142\169\229\174\182\231\161\174\232\174\164\239\188\140\228\188\160\229\155\158\228\187\187\230\132\143\233\157\1580\229\128\188\229\136\153\232\167\134\228\184\186\231\161\174\232\174\164"
  },
  [SMC_Common_PlayerDetailData.ItemUseConditionType.OverrideBuffConfirm] = {
    Name = "OverrideBuffConfirm",
    Desc = "\228\188\154\232\166\134\231\155\150\229\144\140\231\177\187buff\239\188\140\233\156\128\232\166\129\231\142\169\229\174\182\231\161\174\232\174\164\239\188\140\228\188\160\229\155\158\228\187\187\230\132\143\233\157\1580\229\128\188\229\136\153\232\167\134\228\184\186\231\161\174\232\174\164"
  },
  [SMC_Common_PlayerDetailData.ItemUseConditionType.SelectCharacter] = {
    Name = "SelectCharacter",
    Desc = "\233\156\128\232\166\129\233\128\137\230\139\169\228\189\191\231\148\168\233\129\147\229\133\183\231\154\132\231\155\174\230\160\135\232\167\146\232\137\178\239\188\140\228\188\160\229\155\158CharacterID\230\157\165\233\128\137\230\139\169\232\167\146\232\137\178"
  },
  [SMC_Common_PlayerDetailData.ItemUseConditionType.SatietyAvailable] = {
    Name = "SatietyAvailable",
    Desc = "\233\156\128\232\166\129\231\155\174\230\160\135\230\178\161\229\144\131\233\165\177"
  }
}
SMC_Common_PlayerDetailData.AudioIDs = {110173}
SMC_Common_PlayerDetailData.BATTLE_CHARACTER_OVERRIDE_OPTIONS = _SP.SPUtil.MakeConst({})
SMC_Common_PlayerDetailData.SkillIconRootPath = "/Game/UI/Common/Atlas/Icon/Character/CharacterAbility/"
SMC_Common_PlayerDetailData.SkillIconSlot = {
  Attack = 1,
  Strafe = 2,
  Ultimate = 3
}
SMC_Common_PlayerDetailData.SkillIconSlotSuffix = {
  "Attack",
  "Strafe",
  "Ultimate"
}
SMC_Common_PlayerDetailData.CharacterRareQualityFramePath = {
  [_SP.DataManager.DataEnumTypeConfig.ItemRare.Gold] = "/Game/UI/Common/Atlas/Sprites/Common/HeadList/img_common_headlist_quality_01.img_common_headlist_quality_01",
  [_SP.DataManager.DataEnumTypeConfig.ItemRare.Purple] = "/Game/UI/Common/Atlas/Sprites/Common/HeadList/img_common_headlist_quality_02.img_common_headlist_quality_02",
  [_SP.DataManager.DataEnumTypeConfig.ItemRare.Blue] = "/Game/UI/Common/Atlas/Sprites/Common/HeadList/img_common_headlist_quality_03.img_common_headlist_quality_03",
  [_SP.DataManager.DataEnumTypeConfig.ItemRare.Green] = "/Game/UI/Common/Atlas/Sprites/Common/HeadList/img_common_headlist_quality_03.img_common_headlist_quality_03",
  [_SP.DataManager.DataEnumTypeConfig.ItemRare.White] = "/Game/UI/Common/Atlas/Sprites/Common/HeadList/img_common_headlist_quality_03.img_common_headlist_quality_03"
}
return SMC_Common_PlayerDetailData
