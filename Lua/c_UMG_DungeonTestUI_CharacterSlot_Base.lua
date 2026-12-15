local c_UMG_DungeonTestUI_CharacterSlot_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_DungeonTestUI_CharacterSlot_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_HeadIcon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Decrease_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_DungeonTestUI_CharacterSlot_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_DungeonTestUI_CharacterSlot_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_DungeonTestUI_CharacterSlot_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_DungeonTestUI_CharacterSlot_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_DungeonTestUI_CharacterSlot_Base:OnShow Please override this function on Controller")
end

function c_UMG_DungeonTestUI_CharacterSlot_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_DungeonTestUI_CharacterSlot_Base:OnHidden Please override this function on Controller")
end

function c_UMG_DungeonTestUI_CharacterSlot_Base:BindEvent_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_DungeonTestUI_CharacterSlot_Base:BindEvent_Btn_ClickArea_OnClicked Please override this function on Controller")
end

return c_UMG_DungeonTestUI_CharacterSlot_Base
