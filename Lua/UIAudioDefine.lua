local UIAudioDefine = {}
UIAudioDefine.Event = {
  AKE_Set_State_Process_System = 30024,
  AKE_Set_State_System_Gacha = 30257,
  AKE_Set_State_System_Show = 30032,
  AKE_Set_State_System_BigMonthCard = 30603,
  AKE_Set_State_Gacha_Common = 30258,
  AKE_Set_State_Gacha_Preview = 30260,
  AKE_Set_State_Gacha_Award = 30259,
  AKE_Set_State_GachaAward_UpWeaponAwar = 30322,
  AKE_Set_State_GachaAward_CommonAward = 30261
}
local Event = UIAudioDefine.Event
UIAudioDefine.Panel = {
  UMG_GachaUI_Main = {
    Music = {
      Event.AKE_Set_State_System_Gacha,
      Event.AKE_Set_State_Process_System
    },
    Detail = {
      Event.AKE_Set_State_Gacha_Common
    },
    Presets = {
      AwardUpWeapon = {
        Detail = {
          Event.AKE_Set_State_Gacha_Award,
          Event.AKE_Set_State_GachaAward_UpWeaponAwar
        }
      },
      AwardCommon = {
        Detail = {
          Event.AKE_Set_State_Gacha_Award,
          Event.AKE_Set_State_GachaAward_CommonAward
        }
      }
    }
  },
  UMG_CharacterShowPreview_Main = {
    Music = {
      Event.AKE_Set_State_System_Gacha,
      Event.AKE_Set_State_Process_System
    },
    Detail = {
      Event.AKE_Set_State_Gacha_Preview
    }
  },
  UMG_CharacterShow_Main = {
    Music = {
      Event.AKE_Set_State_System_Show,
      Event.AKE_Set_State_Process_System
    }
  },
  UMG_BigMonthCard = {
    Music = {
      Event.AKE_Set_State_System_BigMonthCard,
      Event.AKE_Set_State_Process_System
    }
  }
}
UIAudioDefine.SwitchLockTimeoutTicks = 300
return UIAudioDefine
