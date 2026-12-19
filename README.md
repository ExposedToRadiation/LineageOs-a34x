<div align="center">
  <img src="docs/banner.svg" alt="a34x · an experimental LineageOS port" width="900">

  **LineageOS 23.2 · Samsung Galaxy A34 5G · a34x**

  `UNOFFICIAL` &nbsp; `EXPERIMENTAL` &nbsp; `DOES NOT BOOT`
</div>

> [!CAUTION]
> **Тестовая сборка не загрузилась на устройстве.** Проект находится в ранней стадии портирования и не предназначен для повседневного использования. Установка может привести к потере данных или неработоспособности устройства. Не прошивайте эти сборки без проверенного способа восстановления и резервных копий.

## Состояние проекта

Это **неофициальный**, независимый порт LineageOS 23.2 для `a34x`. Проект не связан с LineageOS или Samsung. Успешная сборка ZIP и проверки файлов на компьютере не означают, что прошивка загружается или работает на телефоне.

При тесте загрузки в журнале присутствовали следующие сообщения:

```text
vbmeta: Public key used to sign data rejected.
init_boot: Please get the approval to use DEBUG_VBMETA
ASSERT: g_boot_info.hdr_loaded
```

Загрузчик отклонил ключ, использованный для подписи `vbmeta`, после чего произошёл ASSERT до передачи управления ядру. На телефоне создателя прошивка не смогла функционировать; предполагается, что разделы `vbmeta` находятся в одном диапазоне аппаратной защиты записи UFS, что ограничивало возможность их записи при проверке. Границы и действие этой защиты, её связь с отказом загрузки и причина ASSERT не подтверждены. Загрузка Android и работа компонентов, включая связь, камеру, шифрование и обновления, **не подтверждены**.

## Сборка

Понадобятся Linux, установленный инструмент [Repo](https://source.android.com/docs/setup/reference/repo), зависимости сборки Android, свободное место для исходников и результатов, а также совместимый vendor tree и необходимые общие репозитории. Дерево устройства содержит готовое ядро и другие предсобранные файлы; лицензии и доступность бинарных компонентов следует проверять отдельно.

```bash
mkdir -p lineage && cd lineage
repo init -u https://github.com/LineageOS/android.git -b lineage-23.2 --git-lfs
repo sync -c -j"$(nproc)"

# Клонируйте ЭТО дерево устройства в device/samsung/a34x.
# Например, после публикации вашей копии:
git clone https://github.com/ExposedToRadiation/LineageOs-a34x device/samsung/a34x

git clone -b A346EXXSADYG1 https://github.com/A34-PeaceZone/android_vendor_samsung_a34x-e vendor/samsung/a34x
git clone -b lineage-23.2 https://github.com/LineageOS/android_device_mediatek_sepolicy_vndr device/mediatek/sepolicy_vndr
git clone -b lineage-23.2 https://github.com/LineageOS/android_device_samsung_slsi_sepolicy device/samsung_slsi/sepolicy
git clone -b lineage-23.2 https://github.com/LineageOS/android_hardware_mediatek hardware/mediatek
git clone -b lineage-23.2 https://github.com/LineageOS/android_hardware_samsung hardware/samsung

# Для сборки без имени пользователя и имени компьютера в свойствах Android.
export BUILD_USERNAME=builder
export BUILD_HOSTNAME=buildhost
source build/envsetup.sh
breakfast a34x
mka bacon
```

Если какой-либо путь уже занят после `repo sync`, проверьте его происхождение и ветку, прежде чем заменять. Результат обычно находится в `out/target/product/a34x/lineage-*-UNOFFICIAL-a34x.zip`. Переменные выше не гарантируют отсутствие личных данных во всех файлах: архивы и их содержимое нужно проверять отдельно.

> [!IMPORTANT]
> Эта инструкция описывает структуру сборки, а не гарантированное воспроизведение конкретного ZIP. При создании тестовой сборки были также локальные изменения в `vendor/samsung/a34x` и `device/mediatek/sepolicy_vndr`, которые в этом репозитории не содержатся. Их отсутствие может привести к ошибкам сборки или отличиям результата. Опорные версии этих деревьев и дополнительные сведения приведены в [заметках для портирования](docs/PORTING.md).

## Для разработчиков портов

Начните с [заметок о сборке, зависимостях и диагностике](docs/PORTING.md). В них собраны наблюдения о схеме разделов, предсобранном ядре, AVB и ограничениях тестирования. Сообщая о проблемах, удаляйте из логов серийные номера, идентификаторы устройства, адреса и локальные пути.

## Релизы

Шаблон описания и порядок подготовки артефактов находятся в [docs/RELEASE.md](docs/RELEASE.md). Готовые локальные ZIP содержат личный идентификатор в метаданных сборки; **публиковать их без новой обезличенной сборки и проверки нельзя**. Публичный релиз и безопасные ZIP пока не подготовлены.

## Авторы и благодарности

- [A34-PeaceZone](https://github.com/A34-PeaceZone/android_device_samsung_a34x-e) — исходное дерево устройства; vendor tree также взят из этого проекта.
- [OpenAI Codex (@codex)](https://github.com/codex) — ИИ-контрибьютор, участвовавший в разработке порта и подготовке репозитория. [История отмеченных коммитов Codex](https://github.com/ExposedToRadiation/LineageOs-a34x/commits?author=codex).
- Большая часть кода этого порта написана с помощью нейросети; изменения требуют самостоятельной проверки и тестирования.
- Спасибо LineageOS и всем авторам исходных компонентов.

## Лицензия

Изменения проекта, для которых авторы вправе выбрать лицензию, распространяются на условиях [Apache License 2.0](LICENSE). Унаследованные исходники сохраняют сведения об авторстве и свои лицензии; прошивки, предсобранные файлы и проприетарные компоненты могут распространяться на иных условиях. Этот файл лицензии не предоставляет прав на компоненты третьих лиц.
