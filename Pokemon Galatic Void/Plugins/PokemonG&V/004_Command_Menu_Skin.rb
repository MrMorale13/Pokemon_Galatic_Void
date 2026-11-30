# Galactic Void skin for the graphical battle command menu.
module GalacticVoidCommandSkin
  def initialize(viewport, z)
    super
    return unless Battle::Scene::CommandMenu::USE_GRAPHICS
    @sprites["background"].setBitmap("Graphics/UI/Battle/GalacticVoid/overlay_command")
    skin = AnimatedBitmap.new("Graphics/UI/Battle/GalacticVoid/cursor_command")
    original = @buttonBitmap
    @buttonBitmap = skin
    @buttons.each do |button|
      button.bitmap = skin.bitmap
      button.src_rect.set(0, 0, skin.width / 2, Battle::Scene::MenuBase::BUTTON_HEIGHT)
    end
    original.dispose
    @msgBox.baseColor = Color.new(248, 240, 255)
    @msgBox.shadowColor = Color.new(59, 43, 75)
    refresh
  end
end

Battle::Scene::CommandMenu.prepend(GalacticVoidCommandSkin)
