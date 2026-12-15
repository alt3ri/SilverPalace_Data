local c_UMG_DungeonTestUI_PauseButton_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_DungeonTestUI_PauseButton_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_DungeonTestUI_PauseButton_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_DungeonTestUI_PauseButton_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_DungeonTestUI_PauseButton_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_DungeonTestUI_PauseButton_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_DungeonTestUI_PauseButton_Base:OnShow Please override this function on Controller")
end

function c_UMG_DungeonTestUI_PauseButton_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_DungeonTestUI_PauseButton_Base:OnHidden Please override this function on Controller")
end

function c_UMG_DungeonTestUI_PauseButton_Base:BindEvent_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_DungeonTestUI_PauseButton_Base:BindEvent_Btn_ClickArea_OnClicked Please override this function on Controller")
end

return c_UMG_DungeonTestUI_PauseButton_Base
