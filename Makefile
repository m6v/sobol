TARGET = sobol4emu
RESOURCES = src/resources.py
TARGET_PATH = /opt/sobol4

all: deb

compile: $(RESOURCES)

deb: clean
	@echo "Подготовка структуры deb-пакета..."
	$(eval BUILD_PATH := $(shell mktemp -d /tmp/deb-build.XXXXXX))
	@cp -r DEBIAN $(BUILD_PATH)

	@echo "Чтение шаблона deb-пакета..."
	$(eval PKG_NAME := $(shell awk '/^Package:/ {print $$2}' DEBIAN/control))
	$(eval BASE_VER  := $(shell awk '/^Version:/ {print $$2}' DEBIAN/control))
	$(eval PKG_ARCH := $(shell awk '/^Architecture:/ {print $$2}' DEBIAN/control))
	$(eval GIT_REV  := $(shell git rev-list --count HEAD 2>/dev/null || echo 0))
	$(eval PKG_VER  := $(BASE_VER).$(GIT_REV))

	@mkdir -p $(BUILD_PATH)$(TARGET_PATH) $(BUILD_PATH)/etc/xdg/autostart
	@cp -r src img ui $(BUILD_PATH)$(TARGET_PATH)
	@cp ibuttons.json $(BUILD_PATH)$(TARGET_PATH)
	@cp ibutton2dbus.desktop $(BUILD_PATH)/etc/xdg/autostart

	@echo "Создание глобальной иконки для меню приложений..."
	@mkdir -p $(BUILD_PATH)/usr/share/pixmaps
	@cp img/sobol.png $(BUILD_PATH)/usr/share/pixmaps/sobol.png

	@echo "Создание ярлыка для запуска имитатора ПАК "Соболь" из главного меню..."
	@mkdir -p $(BUILD_PATH)/usr/share/applications
	@cp sobol4.desktop ibutton2dbus.desktop $(BUILD_PATH)/usr/share/applications

	@mkdir -p $(BUILD_PATH)/etc/skel/Desktop
	@cp -r sobol4.desktop ibutton2dbus.desktop $(BUILD_PATH)/etc/skel/Desktop

	@echo "Создание симлинков на исполняемые файлы..."
	@mkdir -p $(BUILD_PATH)/usr/local/bin
	@ln -sfn $(TARGET_PATH)/src/sobol4.py $(BUILD_PATH)/usr/local/bin/sobol4
	@ln -sfn $(TARGET_PATH)/src/ibutton2dbus.py $(BUILD_PATH)/usr/local/bin/ibutton2dbus

	@echo "Сборка deb-пакета..."
	@dpkg-deb --build --root-owner-group $(BUILD_PATH) $(PKG_NAME)_$(PKG_VER)_$(PKG_ARCH).deb
	@rm -rf $(BUILD_PATH)
	@echo "Пакет  $(PKG_NAME)_$(PKG_VER)_$(PKG_ARCH).deb успешно собран"

# $@ - имя цели ($(RESOURCES))
# $< - имя первого переквизита (prerequisite, зависимость) (src/resources.qrc)
# $^ - список всех пререквизитов (разделенных пробелами)
$(RESOURCES): src/resources.qrc ui/*.ui img/*.png
	pyrcc5 src/resources.qrc -o $@

clean:
	rm -rf $(BUILD_PATH)
	rm -rf src/__pycache__
	rm -f $(RESOURCES) $(PKG_NAME)
