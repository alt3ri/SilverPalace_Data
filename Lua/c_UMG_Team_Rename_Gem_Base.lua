local c_UMG_Team_Rename_Gem_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Team_Rename_Gem_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TeamRename_Title = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamRename_Des = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamRename_Hint = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamRename_Name = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamRename_Cancel = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamRename_OK = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamRename_Num = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamRename_Tips = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamRename_TipsVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HandleKey_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HandleKey_Cancel_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HandleKey_OK_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Team_Rename_Gem_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Team_Rename_Gem_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Team_Rename_Gem_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Team_Rename_Gem_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Team_Rename_Gem_Base:OnShow Please override this function on Controller")
end

function c_UMG_Team_Rename_Gem_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Team_Rename_Gem_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Team_Rename_Gem_Base:BindEvent_Btn_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Team_Rename_Gem_Base:BindEvent_Btn_Close_OnClicked Please override this function on Controller")
end

function c_UMG_Team_Rename_Gem_Base:BindEvent_Btn_Cancel_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Team_Rename_Gem_Base:BindEvent_Btn_Cancel_OnClicked Please override this function on Controller")
end

function c_UMG_Team_Rename_Gem_Base:BindEvent_Btn_OK_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Team_Rename_Gem_Base:BindEvent_Btn_OK_OnClicked Please override this function on Controller")
end

function c_UMG_Team_Rename_Gem_Base:BindEvent_Text_Name_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_Team_Rename_Gem_Base:BindEvent_Text_Name_OnTextChanged Please override this function on Controller")
end

function c_UMG_Team_Rename_Gem_Base:BindEvent_Text_Name_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_Team_Rename_Gem_Base:BindEvent_Text_Name_OnTextCommitted Please override this function on Controller")
end

return c_UMG_Team_Rename_Gem_Base
