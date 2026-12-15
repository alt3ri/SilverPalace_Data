local c_UMG_Login_LevelSelectV1 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local CommonDefine = require("Global/Common/CommonDefine")

function c_UMG_Login_LevelSelectV1:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  if _SP.GEnv.Platform == "IOS" then
    self.WidgetBP.Button_CharacterTest:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Button_BossTest:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Button_CERoamingMode:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Login_LevelSelectV1:OnShow()
end

function c_UMG_Login_LevelSelectV1:OnHidden()
  _SP.SPUtil.ShowMouseCursor(false, "UMG_Login_LevelSelect")
end

function c_UMG_Login_LevelSelectV1:TravelToMap(TargetMapID, DesignateModuleType)
  self.ParentSubModule.MainModule:BeginLeaveLoginForWorld()
  self.ParentSubModule.MainModule.SubModules.WorldRegionModule:TravelToMap(TargetMapID, DesignateModuleType)
end

function c_UMG_Login_LevelSelectV1:Button_BossTest_OnButtonClicked()
end

function c_UMG_Login_LevelSelectV1:Button_BattleTest_OnButtonClicked()
end

function c_UMG_Login_LevelSelectV1:Button_CharacterTest_OnButtonClicked()
end

function c_UMG_Login_LevelSelectV1:Button_CERoamingMode_OnButtonClicked()
end

function c_UMG_Login_LevelSelectV1:Button_SilverPalaceRoamingMode_OnButtonClicked()
end

function c_UMG_Login_LevelSelectV1:Button_RenderTest_OnButtonClicked()
end

function c_UMG_Login_LevelSelectV1:Button_EmptyRoamingMode_OnButtonClicked()
end

function c_UMG_Login_LevelSelectV1:Button_MaterialInstance_OnButtonClicked()
end

function c_UMG_Login_LevelSelectV1:BindEvent_Button_DungeonTest_ButtonClickedEvent()
end

return c_UMG_Login_LevelSelectV1
