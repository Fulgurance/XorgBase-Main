class Target < ISM::Software

    module Default
        Libepoxy = "Libepoxy"
        LibepoxyEnabled = "true"
        LibepoxyDisabled = "false"
        Libtirpc = "Libtirpc"
        LibtirpcEnabled = "true"
        LibtirpcDisabled = "false"
        Mesa = "Mesa"
        GlxEnabled = "-Dglx=true"
        GlxDisabled = "-Dglx=false"
    end

    def prepare
        @buildDirectory = true
        super
    rescue ismFailure
        ISM::Error.propagate(ismFailure)
    end

    def configure
        super

        libepoxyMode = Default::LibepoxyDisabled

        if option(Default::Libepoxy)
            libepoxyMode = Default::LibepoxyEnabled
        end

        libtirpcMode = Default::LibtirpcDisabled

        if option(Default::Libtirpc)
            libtirpcMode = Default::LibtirpcEnabled
        end

        glxMode = Default::GlxDisabled

        if option(Default::Mesa)
            glxMode = Default::GlxEnabled
        end

        runMesonCommand(arguments:  "setup                                              \
                                    --reconfigure                                       \
                                    #{@buildDirectoryNames["MainBuild"]}                \
                                    --prefix=/usr                                       \
                                    --buildtype=release                                 \
                                    -Dxkb_output_dir=/var/lib/xkb                       \
                                    #{glxMode}                                          \
                                    -Dxdmcp=false                                       \
                                    -Dglamor=#{libepoxyMode}                            \
                                    -Dsecure-rpc=#{libtirpcMode}",
                        path:       mainWorkDirectoryPath)
    rescue ismFailure
        ISM::Error.propagate(ismFailure)
    end

    def build
        super

        runNinjaCommand(path: buildDirectoryPath)
    rescue ismFailure
        ISM::Error.propagate(ismFailure)
    end

    def prepareInstallation
        super

        runNinjaCommand(arguments:      "install",
                        path:           buildDirectoryPath,
                        environment:    {"DESTDIR" => "#{builtSoftwareDirectoryPath}#{rootPath}"})

        makeDirectory("#{builtSoftwareDirectoryPath}#{rootPath}etc/sysconfig")

        createFilesData = <<-CODE
        /tmp/.X11-unix dir 1777 root root
        CODE
        fileWriteData("#{builtSoftwareDirectoryPath}#{rootPath}etc/sysconfig/createfiles",createFilesData)
    rescue ismFailure
        ISM::Error.propagate(ismFailure)
    end

end
