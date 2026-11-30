# Player-side Void Corruption uses the Fight menu's existing Action input.
module GalacticVoidCorruption
  module PlayerFightScene
    def pbFightMenu(index, mega_possible = false, &choose)
      battler = @battle.battlers[index]
      data = battler.pokemon.getCorruptionData if battler&.pbOwnedByPlayer?
      eligible = data && data[1] == GalacticVoidCorruption::VOID &&
                 (@battle.pbCanCorrupt?(index) || @battle.pbRegisteredCorruption?(index))
      return super unless eligible

      menu = @sprites["fightWindow"]
      menu.void_battle = @battle
      begin
        super(index, true) do |command|
          if command == -2
            @battle.pbToggleRegisteredCorruption(index)
            menu.refreshMegaEvolutionButton
            next false
          end
          @battle.pbUnregisterCorruption(index) if command == -1 || command == -3
          choose.call(command)
        end
      ensure
        menu.void_battle = nil
        menu.refreshMegaEvolutionButton
      end
    end
  end

  module PlayerFightButton
    attr_writer :void_battle

    def refreshMegaEvolutionButton
      super
      return unless @megaButton
      unless @void_battle && @battler
        @megaButton.bitmap = @megaEvoBitmap.bitmap
        @megaButton.src_rect.set(0, (@mode - 1) * @megaEvoBitmap.height / 2,
                                 @megaEvoBitmap.width, @megaEvoBitmap.height / 2)
        @megaButton.y = y - @megaEvoBitmap.height / 2
        return
      end
      @void_cursor ||= AnimatedBitmap.new("Graphics/UI/Battle/cursor_void_corruption")
      height = @void_cursor.height / 2
      selected = @void_battle.pbRegisteredCorruption?(@battler.index)
      @megaButton.bitmap = @void_cursor.bitmap
      @megaButton.src_rect.set(0, selected ? height : 0, @void_cursor.width, height)
      @megaButton.y = y - height
    end

    def dispose
      super
      @void_cursor&.dispose
    end
  end
end

Battle::Scene.prepend(GalacticVoidCorruption::PlayerFightScene)
Battle::Scene::FightMenu.prepend(GalacticVoidCorruption::PlayerFightButton)
