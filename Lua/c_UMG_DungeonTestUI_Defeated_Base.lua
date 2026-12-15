local c_UMG_DungeonTestUI_Defeated_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_DungeonTestUI_Defeated_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_FightTotalTime_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_DungeonTestUI_Defeated_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_DungeonTestUI_Defeated_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_DungeonTestUI_Defeated_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_DungeonTestUI_Defeated_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_DungeonTestUI_Defeated_Base:OnShow Please override this function on Controller")
end

function c_UMG_DungeonTestUI_Defeated_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_DungeonTestUI_Defeated_Base:OnHidden Please override this function on Controller")
end

function c_UMG_DungeonTestUI_Defeated_Base:BindEvent_Btn_Switch_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_DungeonTestUI_Defeated_Base:BindEvent_Btn_Switch_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_DungeonTestUI_Defeated_Base:BindEvent_Btn_Again_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_DungeonTestUI_Defeated_Base:BindEvent_Btn_Again_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_DungeonTestUI_Defeated_Base
