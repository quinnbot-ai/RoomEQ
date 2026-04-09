import UIKit

final class PDFReportGenerator {
    private let pageWidth: CGFloat = 612
    private let pageHeight: CGFloat = 792
    private let margin: CGFloat = 50

    func generateReport(measurement: Measurement, room: Room) -> Data {
        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight))

        return renderer.pdfData { context in
            context.beginPage()
            var y = margin

            y = drawHeader(y: y, room: room, measurement: measurement)
            y = drawSummary(y: y, measurement: measurement)
            y = drawRT60Table(y: y, measurement: measurement)
            y = drawProblems(y: y, measurement: measurement, room: room, context: context)
            drawFooter(page: 1)
        }
    }

    private func drawHeader(y: CGFloat, room: Room, measurement: Measurement) -> CGFloat {
        var currentY = y

        let titleAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 22, weight: .bold),
            .foregroundColor: UIColor.black
        ]
        "ACOUSTIC ANALYSIS REPORT".draw(at: CGPoint(x: margin, y: currentY), withAttributes: titleAttrs)
        currentY += 32

        let subtitleAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 11),
            .foregroundColor: UIColor.darkGray
        ]

        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        dateFormatter.timeStyle = .short

        let lines = [
            "Room: \(room.name) (\(room.roomType.capitalized))",
            room.widthFeet.flatMap { w in room.lengthFeet.flatMap { l in room.heightFeet.map { h in "Dimensions: \(Int(w)) x \(Int(l)) x \(Int(h)) ft" } } } ?? "",
            "Date: \(dateFormatter.string(from: measurement.createdAt))",
            "Mode: \(measurement.mode.capitalized)",
            "Overall Grade: \(measurement.overallGrade)"
        ].filter { !$0.isEmpty }

        for line in lines {
            line.draw(at: CGPoint(x: margin, y: currentY), withAttributes: subtitleAttrs)
            currentY += 16
        }
        currentY += 8

        let path = UIBezierPath()
        path.move(to: CGPoint(x: margin, y: currentY))
        path.addLine(to: CGPoint(x: pageWidth - margin, y: currentY))
        UIColor.gray.setStroke()
        path.lineWidth = 0.5
        path.stroke()
        currentY += 16

        return currentY
    }

    private func drawSummary(y: CGFloat, measurement: Measurement) -> CGFloat {
        var currentY = y

        let sectionAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 14, weight: .semibold),
            .foregroundColor: UIColor.black
        ]
        let bodyAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 11),
            .foregroundColor: UIColor.darkGray
        ]

        "Summary".draw(at: CGPoint(x: margin, y: currentY), withAttributes: sectionAttrs)
        currentY += 20

        let rect = CGRect(x: margin + 10, y: currentY, width: pageWidth - margin * 2 - 10, height: 60)
        measurement.summaryText.draw(in: rect, withAttributes: bodyAttrs)
        currentY += 70

        return currentY
    }

    private func drawRT60Table(y: CGFloat, measurement: Measurement) -> CGFloat {
        var currentY = y

        let sectionAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 14, weight: .semibold),
            .foregroundColor: UIColor.black
        ]
        let headerAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 10, weight: .semibold),
            .foregroundColor: UIColor.black
        ]
        let cellAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 10),
            .foregroundColor: UIColor.darkGray
        ]

        "RT60 by Octave Band".draw(at: CGPoint(x: margin, y: currentY), withAttributes: sectionAttrs)
        currentY += 20

        let columns: [(String, CGFloat)] = [
            ("Frequency", margin),
            ("RT60 (s)", margin + 120),
            ("Status", margin + 240)
        ]

        for (header, x) in columns {
            header.draw(at: CGPoint(x: x, y: currentY), withAttributes: headerAttrs)
        }
        currentY += 16

        for (i, freq) in measurement.rt60Frequencies.enumerated() {
            let label = freq >= 1000 ? "\(Int(freq / 1000)) kHz" : "\(Int(freq)) Hz"
            let rt60 = i < measurement.rt60Bands.count ? measurement.rt60Bands[i] : 0
            let status = rt60 > 0.8 ? "HIGH" : (rt60 > 0.5 ? "WARN" : "OK")

            label.draw(at: CGPoint(x: columns[0].1, y: currentY), withAttributes: cellAttrs)
            String(format: "%.2f", rt60).draw(at: CGPoint(x: columns[1].1, y: currentY), withAttributes: cellAttrs)
            status.draw(at: CGPoint(x: columns[2].1, y: currentY), withAttributes: cellAttrs)
            currentY += 16
        }
        currentY += 12

        return currentY
    }

    private func drawProblems(y: CGFloat, measurement: Measurement, room: Room, context: UIGraphicsPDFRendererContext) -> CGFloat {
        var currentY = y

        let sectionAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 14, weight: .semibold),
            .foregroundColor: UIColor.black
        ]
        let bodyAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 11),
            .foregroundColor: UIColor.darkGray
        ]

        let treatments = TreatmentDatabase.shared.treatmentsFor(problems: measurement.problems, roomType: room.roomType)

        if treatments.isEmpty {
            "No problems detected.".draw(at: CGPoint(x: margin, y: currentY), withAttributes: bodyAttrs)
            return currentY + 20
        }

        "Problems & Recommendations".draw(at: CGPoint(x: margin, y: currentY), withAttributes: sectionAttrs)
        currentY += 20

        for treatment in treatments {
            if currentY > pageHeight - 120 {
                drawFooter(page: 1)
                context.beginPage()
                currentY = margin
            }

            treatment.name.draw(at: CGPoint(x: margin + 10, y: currentY), withAttributes: [
                .font: UIFont.systemFont(ofSize: 12, weight: .semibold),
                .foregroundColor: UIColor.black
            ])
            currentY += 16

            let descRect = CGRect(x: margin + 10, y: currentY, width: pageWidth - margin * 2 - 10, height: 40)
            treatment.description.draw(in: descRect, withAttributes: bodyAttrs)
            currentY += 44

            for solution in treatment.solutions {
                let solRect = CGRect(x: margin + 20, y: currentY, width: pageWidth - margin * 2 - 20, height: 30)
                "• \(solution.description) (\(solution.effectiveness))".draw(in: solRect, withAttributes: bodyAttrs)
                currentY += 34
            }
            currentY += 8
        }

        return currentY
    }

    private func drawFooter(page: Int) {
        let footerAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 8),
            .foregroundColor: UIColor.gray
        ]
        let footerY = pageHeight - 30

        "Generated by RoomEQ — Open Source Acoustic Room Analyzer".draw(
            at: CGPoint(x: margin, y: footerY), withAttributes: footerAttrs
        )
        "Page \(page)".draw(
            at: CGPoint(x: pageWidth - margin - 40, y: footerY), withAttributes: footerAttrs
        )
    }
}
