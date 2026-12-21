class Target < ISM::Software

    module Default
        Libepoxy = "Libepoxy"
        LibepoxyEnabled = "true"
        LibepoxyDisabled = "false"
        LibXdmcp = "LibXdmcp"
        LibXdmcpEnabled = "true"
        LibXdmcpDisabled = "false"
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

        libXdmcpMode = Default::LibXdmcpDisabled

        if option(Default::LibXdmcp)
            libXdmcpMode = Default::LibXdmcpEnabled
        end

        libtirpcMode = Default::LibtirpcDisabled

        if option(Default::Libtirpc)
            libtirpcMode = Default::LibtirpcEnabled
        end

        glxMode = Default::GlxDisabled

        if option(Default::Mesa)
            glxMode = Default::GlxEnabled
        end

        runMesonCommand(arguments:  "setup                                                  \
                                    --reconfigure                                           \
                                    #{@buildDirectoryNames["MainBuild"]}                    \
                                    --prefix=/usr                                           \
                                    --localstatedir=/var                                    \
                                    -Dsuid_wrapper=true                                     \
                                    -Dglamor=#{libepoxyMode}                                \
                                    #{glxMode}                                              \
                                    -Dxdmcp=#{libXdmcpMode}                                 \
                                    -Dsecure-rpc=#{libtirpcMode}                            \
                                    -Dxkb_output_dir=/var/lib/xkb",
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

        makeDirectory("#{builtSoftwareDirectoryPath}#{rootPath}etc/X11/xorg.conf.d")
        makeDirectory("#{builtSoftwareDirectoryPath}#{rootPath}etc/sysconfig")

        if File.exists?("#{rootPath}etc/sysconfig/createfiles")
            copyFile(   "/etc/sysconfig/createfiles",
                        "#{builtSoftwareDirectoryPath}#{rootPath}etc/sysconfig/createfiles")
        else
            generateEmptyFile("#{builtSoftwareDirectoryPath}#{rootPath}etc/sysconfig/createfiles")
        end

        createFilesData = <<-CODE
        /tmp/.ICE-unix dir 1777 root root
        /tmp/.X11-unix dir 1777 root root
        CODE
        fileUpdateContent("#{builtSoftwareDirectoryPath}#{rootPath}etc/sysconfig/createfiles",createFilesData)
    rescue ismFailure
        ISM::Error.propagate(ismFailure)
    end

end
