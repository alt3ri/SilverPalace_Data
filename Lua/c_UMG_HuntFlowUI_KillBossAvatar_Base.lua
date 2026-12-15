local c_UMG_HuntFlowUI_KillBossAvatar_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HuntFlowUI_KillBossAvatar_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    BossAvatar_Overlay_Killed_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BattleResults_ClaimPrompt_SPTxt_TitleItem_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BossAvatar_CP_Killed_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BossAvatar_Text_KilledName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BossAvatar_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BossAvatar_Overlay_KilledName_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_HuntFlowUI_KillBossAvatar_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_HuntFlowUI_KillBossAvatar_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_HuntFlowUI_KillBossAvatar_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_HuntFlowUI_KillBossAvatar_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_HuntFlowUI_KillBossAvatar_Base:OnShow Please override this function on Controller")
end

function c_UMG_HuntFlowUI_KillBossAvatar_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_HuntFlowUI_KillBossAvatar_Base:OnHidden Please override this function on Controller")
end

return c_UMG_HuntFlowUI_KillBossAvatar_Base
