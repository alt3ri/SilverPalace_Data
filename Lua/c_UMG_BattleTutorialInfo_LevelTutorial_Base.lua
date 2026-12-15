local c_UMG_BattleTutorialInfo_LevelTutorial_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BattleTutorialInfo_LevelTutorial_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UniFallView_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UniFallView_Right_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UniFallView_Right_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UniFallView_Right_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_LevelTutorial_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BattleTutorialInfo_LevelTutorial_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_LevelTutorial_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BattleTutorialInfo_LevelTutorial_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_LevelTutorial_Base:OnShow Please override this function on Controller")
end

function c_UMG_BattleTutorialInfo_LevelTutorial_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_LevelTutorial_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BattleTutorialInfo_LevelTutorial_Base:BindEvent_UniFallView_Right_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_LevelTutorial_Base:BindEvent_UniFallView_Right_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_BattleTutorialInfo_LevelTutorial_Base:BindEvent_UniFallView_Right_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_LevelTutorial_Base:BindEvent_UniFallView_Right_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_BattleTutorialInfo_LevelTutorial_Base:BindEvent_UniFallView_Right_BP_OnListInitFinished()
  _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_LevelTutorial_Base:BindEvent_UniFallView_Right_BP_OnListInitFinished Please override this function on Controller")
end

return c_UMG_BattleTutorialInfo_LevelTutorial_Base
