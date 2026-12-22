package se.sundsvall.invoicecache.integration.raindance.mapper;

import java.sql.Timestamp;
import java.time.LocalDate;
import java.util.Objects;
import java.util.Optional;
import java.util.regex.Pattern;
import org.apache.commons.lang3.StringUtils;
import org.springframework.stereotype.Component;
import se.sundsvall.invoicecache.api.model.InvoiceStatus;
import se.sundsvall.invoicecache.integration.db.entity.InvoiceEntity;
import se.sundsvall.invoicecache.integration.raindance.RaindanceQueryResultDto;
import se.sundsvall.invoicecache.util.OCR;

import static org.apache.commons.lang3.StringUtils.trim;
import static se.sundsvall.invoicecache.util.OCR.IN_PATTERN;

@Component
public class RaindanceToInvoiceMapper {

	private static final Pattern ZIP_AND_CITY_PATTERN = Pattern.compile("^(?:[sS]-)?(\\d{3})\\s?(\\d{2})\\s?(.{2,})$");

	private static final String MUNICIPALITY_ID = "2281"; // Hardcoded for now

	public InvoiceEntity mapRaindanceDtoToInvoice(final RaindanceQueryResultDto dto) {
		final InvoiceEntity invoice = new InvoiceEntity();

		invoice.setClaimLevel(dto.getKravniva());
		invoice.setCustomerId(trim(dto.getKundid()));
		invoice.setCustomerName(trim(dto.getKundidText()));
		invoice.setCustomerName2(trim(dto.getNamn2()));
		invoice.setCustomerType(trim(dto.getKundrtyp()));
		invoice.setFileName(trim(dto.getFilnamn()));
		invoice.setInvoiceAmount(dto.getBeloppSek());
		invoice.setInvoiceCreatedDate(mapTimeStampToLocalDate(dto.getUtskrdatum()));
		invoice.setInvoiceDate(mapTimeStampToLocalDate(dto.getFakturadatum()));
		invoice.setInvoiceDueDate(mapTimeStampToLocalDate(dto.getForfallodatum()));
		invoice.setInvoiceNumber(trim(String.valueOf(dto.getNr())));
		invoice.setInvoiceReference(trim(dto.getVREF()));
		invoice.setInvoiceReminderDate(mapTimeStampToLocalDate(dto.getBetpamdatum()));
		if (dto.isVoid()) {
			invoice.setInvoiceStatus(InvoiceStatus.VOID.getStatus());
		} else {
			invoice.setInvoiceStatus(trim(dto.getFaktstatus()));
		}
		invoice.setInvoiceStatus2(trim(dto.getFaktstatus2()));
		invoice.setOcrNumber(trim(getOrCalculateOcr(dto)));
		invoice.setOrganizationNumber(trim(dto.getOrgnr()));
		invoice.setPaidAmount(dto.getBetaltSek());
		invoice.setPaymentStatus(trim(dto.getTabBehand()));
		invoice.setStreet(trim(dto.getAdr2()));
		invoice.setVat(dto.getMomsVal());
		invoice.setMunicipalityId(MUNICIPALITY_ID);

		setZipAndCityIfCorrectFormat(dto, invoice);

		return invoice;
	}

	/**
	 * Map reminder date. If it's the default value in raindance, the SQL query will map it to null.
	 *
	 * @param  timestamp - might be null
	 * @return           LocalDate or null
	 */
	LocalDate mapTimeStampToLocalDate(final Timestamp timestamp) {
		return Optional.ofNullable(timestamp)
			.map(date -> date.toLocalDateTime().toLocalDate())
			.orElse(null);
	}

	/**
	 * Parse zip and city from "ort", e.g. "876 23 SOME_CITY", "87623 SOME_CITY" or "S-876 23 SOME_CITY". The zip is always
	 * set
	 * as "876 23". If the format isn't recognized, e.g. "NO-0251 Oslo", the city gets the full value and zip will be null.
	 *
	 * @param dto     - raindance dto
	 * @param invoice - invoice entity
	 */
	void setZipAndCityIfCorrectFormat(final RaindanceQueryResultDto dto, final InvoiceEntity invoice) {
		final var ort = trim(dto.getOrt());
		final var matcher = ZIP_AND_CITY_PATTERN.matcher(Objects.toString(ort, ""));
		if (matcher.matches()) {
			invoice.setZip(matcher.group(1) + " " + matcher.group(2));
			invoice.setCity(matcher.group(3).trim());
		} else {
			invoice.setCity(ort);
		}
	}

	/**
	 * Check if the OCR-number is present. If not, also check that the customerType is "KA". If that's the case, generate an
	 * OCR number.
	 *
	 * @param  dto - raindance dto
	 * @return     the OCR-number
	 */
	String getOrCalculateOcr(final RaindanceQueryResultDto dto) {
		// Check if the OCR-number is missing, and we have the correct customer type, then calculate it.
		if (isOcrBlankAndCustomerTypeKA(dto) && blopnrAndBeadatIsPresent(dto)) {
			// Also check that we have blopnr and beadat
			return OCR.generate(dto.getZ11_blopnr(), dto.getZ11_beadat()
				.toLocalDateTime()
				.format(IN_PATTERN));
		}

		return dto.getOcrnr();
	}

	boolean isOcrBlankAndCustomerTypeKA(final RaindanceQueryResultDto dto) {
		return StringUtils.isBlank(dto.getOcrnr()) && "KA".equalsIgnoreCase(dto.getKundrtyp().trim());
	}

	boolean blopnrAndBeadatIsPresent(final RaindanceQueryResultDto dto) {
		return (dto.getZ11_blopnr() != 0) && (dto.getZ11_beadat() != null);
	}

}
